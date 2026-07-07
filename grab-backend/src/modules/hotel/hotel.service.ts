import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, SelectQueryBuilder } from 'typeorm';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { HotelRoom } from '../../database/entities/hotel-room.entity';
import { HotelBooking, BookingStatus } from '../../database/entities/hotel-booking.entity';
import { SearchHotelsDto } from './dto/search-hotels.dto';

const DEFAULT_RADIUS_KM = 10;
const DEFAULT_PAGE = 1;
const DEFAULT_LIMIT = 20;
const KM_TO_DEGREES = 111;

export interface HotelSearchResult {
  hotels: Merchant[];
  total: number;
  page: number;
  limit: number;
}

@Injectable()
export class HotelService {
  constructor(
    @InjectRepository(Merchant)
    private readonly merchantRepository: Repository<Merchant>,
    @InjectRepository(HotelRoom)
    private readonly roomRepository: Repository<HotelRoom>,
    @InjectRepository(HotelBooking)
    private readonly bookingRepository: Repository<HotelBooking>,
  ) {}

  async searchHotels(filters: SearchHotelsDto): Promise<HotelSearchResult> {
    const page = filters.page ?? DEFAULT_PAGE;
    const limit = filters.limit ?? DEFAULT_LIMIT;
    const radius = filters.radius ?? DEFAULT_RADIUS_KM;

    const qb = this.merchantRepository
      .createQueryBuilder('merchant')
      .where('merchant.merchantType = :type', { type: MerchantType.HOTEL })
      .andWhere('merchant.isActive = :active', { active: true });

    this.applyLocationFilter(qb, filters.lat, filters.lng, radius);
    this.applyPriceFilter(qb, filters.priceMin, filters.priceMax);
    this.applyRatingFilter(qb, filters.rating);

    const total = await qb.getCount();

    const hotels = await qb
      .skip((page - 1) * limit)
      .take(limit)
      .getMany();

    return { hotels, total, page, limit };
  }

  async getHotel(id: string): Promise<Merchant> {
    const hotel = await this.merchantRepository.findOne({
      where: { id, merchantType: MerchantType.HOTEL, isActive: true },
    });

    if (!hotel) {
      throw new NotFoundException('Hotel not found');
    }

    return hotel;
  }

  async getAvailableRooms(
    hotelId: string,
    checkIn: string,
    checkOut: string,
    guests?: number,
  ): Promise<HotelRoom[]> {
    await this.getHotel(hotelId);

    const bookedRoomIds = await this.findBookedRoomIds(hotelId, checkIn, checkOut);

    const qb = this.roomRepository
      .createQueryBuilder('room')
      .where('room.merchantId = :hotelId', { hotelId })
      .andWhere('room.isAvailable = :available', { available: true });

    if (bookedRoomIds.length > 0) {
      qb.andWhere('room.id NOT IN (:...bookedRoomIds)', { bookedRoomIds });
    }

    if (guests) {
      qb.andWhere('room.maxOccupancy >= :guests', { guests });
    }

    return qb.getMany();
  }

  private applyLocationFilter(
    qb: SelectQueryBuilder<Merchant>,
    lat?: number,
    lng?: number,
    radius?: number,
  ): void {
    if (lat == null || lng == null) return;

    const radiusDegrees = (radius ?? DEFAULT_RADIUS_KM) / KM_TO_DEGREES;

    qb.andWhere(
      `ST_DWithin(
        merchant.location,
        ST_SetSRID(ST_MakePoint(:lng, :lat), 4326),
        :radius
      )`,
      { lng, lat, radius: radiusDegrees },
    );
  }

  private applyPriceFilter(
    qb: SelectQueryBuilder<Merchant>,
    priceMin?: number,
    priceMax?: number,
  ): void {
    if (priceMin == null && priceMax == null) return;

    const conditions: string[] = ['r.isAvailable = true'];
    const params: Record<string, number> = {};

    if (priceMin != null) {
      conditions.push('r.basePrice >= :priceMin');
      params.priceMin = priceMin;
    }
    if (priceMax != null) {
      conditions.push('r.basePrice <= :priceMax');
      params.priceMax = priceMax;
    }

    const whereClause = conditions.join(' AND ');
    const subQuery = this.roomRepository
      .createQueryBuilder('r')
      .select('r.merchantId')
      .where(whereClause, params)
      .getQuery();

    qb.andWhere(`merchant.id IN (${subQuery})`);
    qb.setParameters(params);
  }

  private applyRatingFilter(
    qb: SelectQueryBuilder<Merchant>,
    rating?: number,
  ): void {
    if (rating == null) return;
    qb.andWhere('merchant.rating >= :rating', { rating });
  }

  private async findBookedRoomIds(
    hotelId: string,
    checkIn: string,
    checkOut: string,
  ): Promise<string[]> {
    const overlappingBookings = await this.bookingRepository
      .createQueryBuilder('booking')
      .select('booking.roomId')
      .where('booking.hotelId = :hotelId', { hotelId })
      .andWhere('booking.status NOT IN (:...excludedStatuses)', {
        excludedStatuses: [BookingStatus.CANCELLED, BookingStatus.CHECKED_OUT],
      })
      .andWhere('booking.checkInDate < :checkOut', { checkOut })
      .andWhere('booking.checkOutDate > :checkIn', { checkIn })
      .getMany();

    return overlappingBookings.map((b) => b.roomId);
  }
}
