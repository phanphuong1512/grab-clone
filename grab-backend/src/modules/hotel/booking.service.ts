import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, LessThan, MoreThan, Not } from 'typeorm';
import {
  HotelBooking,
  BookingStatus,
  PaymentStatus,
} from '../../database/entities/hotel-booking.entity';
import { HotelRoom } from '../../database/entities/hotel-room.entity';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { CreateBookingDto } from './dto/create-booking.dto';

const MS_PER_DAY = 1000 * 60 * 60 * 24;

interface BookingHistoryFilters {
  status?: BookingStatus;
  page?: number;
  limit?: number;
}

export interface BookingHistoryResult {
  bookings: HotelBooking[];
  total: number;
  page: number;
  limit: number;
}

@Injectable()
export class BookingService {
  constructor(
    @InjectRepository(HotelBooking)
    private readonly bookingRepository: Repository<HotelBooking>,
    @InjectRepository(HotelRoom)
    private readonly roomRepository: Repository<HotelRoom>,
    @InjectRepository(Merchant)
    private readonly merchantRepository: Repository<Merchant>,
  ) {}

  async createBooking(customerId: string, dto: CreateBookingDto): Promise<HotelBooking> {
    const hotel = await this.validateHotel(dto.hotelId);
    const room = await this.validateRoom(dto.roomId, dto.hotelId);
    this.validateDates(dto.checkInDate, dto.checkOutDate);
    this.validateGuests(dto.guests.adults, room.maxOccupancy);

    await this.ensureNoOverlap(dto.roomId, dto.checkInDate, dto.checkOutDate);

    const totalNights = this.calculateNights(dto.checkInDate, dto.checkOutDate);
    const totalAmount = Number(room.basePrice) * totalNights;

    const booking = this.bookingRepository.create({
      customerId,
      hotelId: dto.hotelId,
      roomId: dto.roomId,
      status: BookingStatus.CONFIRMED,
      checkInDate: dto.checkInDate,
      checkOutDate: dto.checkOutDate,
      guests: dto.guests,
      totalNights,
      pricePerNight: Number(room.basePrice),
      totalAmount,
      paymentMethod: dto.paymentMethod,
      paymentStatus: PaymentStatus.PAID,
      specialRequests: dto.specialRequests ?? null,
      confirmedAt: new Date(),
    });

    return this.bookingRepository.save(booking);
  }

  async getBooking(bookingId: string): Promise<HotelBooking> {
    const booking = await this.bookingRepository.findOne({
      where: { id: bookingId },
      relations: { room: true, hotel: true },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found');
    }

    return booking;
  }

  async modifyBooking(
    bookingId: string,
    dto: Partial<CreateBookingDto>,
  ): Promise<HotelBooking> {
    const booking = await this.getBooking(bookingId);

    if (booking.status === BookingStatus.CANCELLED) {
      throw new BadRequestException('Cannot modify a cancelled booking');
    }

    if (booking.status === BookingStatus.CHECKED_OUT) {
      throw new BadRequestException('Cannot modify a completed booking');
    }

    const checkInDate = dto.checkInDate ?? booking.checkInDate;
    const checkOutDate = dto.checkOutDate ?? booking.checkOutDate;

    if (dto.checkInDate || dto.checkOutDate) {
      this.validateDates(checkInDate, checkOutDate);
      await this.ensureNoOverlap(booking.roomId, checkInDate, checkOutDate, bookingId);
    }

    const totalNights = this.calculateNights(checkInDate, checkOutDate);
    const totalAmount = booking.pricePerNight * totalNights;

    const updatedBooking = {
      ...booking,
      checkInDate,
      checkOutDate,
      totalNights,
      totalAmount,
      specialRequests: dto.specialRequests ?? booking.specialRequests,
      guests: dto.guests ?? booking.guests,
    };

    return this.bookingRepository.save(updatedBooking);
  }

  async cancelBooking(bookingId: string, userId: string): Promise<HotelBooking> {
    const booking = await this.getBooking(bookingId);

    if (booking.customerId !== userId) {
      throw new ForbiddenException('You can only cancel your own bookings');
    }

    if (booking.status === BookingStatus.CANCELLED) {
      throw new BadRequestException('Booking is already cancelled');
    }

    if (booking.status === BookingStatus.CHECKED_OUT) {
      throw new BadRequestException('Cannot cancel a completed booking');
    }

    const cancelledBooking = {
      ...booking,
      status: BookingStatus.CANCELLED,
      cancelledAt: new Date(),
    };

    return this.bookingRepository.save(cancelledBooking);
  }

  async checkIn(bookingId: string): Promise<HotelBooking> {
    const booking = await this.getBooking(bookingId);

    if (booking.status !== BookingStatus.CONFIRMED) {
      throw new BadRequestException('Only confirmed bookings can be checked in');
    }

    const checkedInBooking = {
      ...booking,
      status: BookingStatus.CHECKED_IN,
      checkedInAt: new Date(),
    };

    return this.bookingRepository.save(checkedInBooking);
  }

  async checkOut(bookingId: string): Promise<HotelBooking> {
    const booking = await this.getBooking(bookingId);

    if (booking.status !== BookingStatus.CHECKED_IN) {
      throw new BadRequestException('Only checked-in bookings can be checked out');
    }

    const checkedOutBooking = {
      ...booking,
      status: BookingStatus.CHECKED_OUT,
      checkedOutAt: new Date(),
    };

    return this.bookingRepository.save(checkedOutBooking);
  }

  async getHistory(
    userId: string,
    filters: BookingHistoryFilters,
  ): Promise<BookingHistoryResult> {
    const page = filters.page ?? 1;
    const limit = filters.limit ?? 20;

    const qb = this.bookingRepository
      .createQueryBuilder('booking')
      .where('booking.customerId = :userId', { userId });

    if (filters.status) {
      qb.andWhere('booking.status = :status', { status: filters.status });
    }

    qb.orderBy('booking.createdAt', 'DESC');

    const total = await qb.getCount();
    const bookings = await qb
      .skip((page - 1) * limit)
      .take(limit)
      .getMany();

    return { bookings, total, page, limit };
  }

  private async validateHotel(hotelId: string): Promise<Merchant> {
    const hotel = await this.merchantRepository.findOne({
      where: { id: hotelId, merchantType: MerchantType.HOTEL, isActive: true },
    });

    if (!hotel) {
      throw new NotFoundException('Hotel not found');
    }

    return hotel;
  }

  private async validateRoom(roomId: string, hotelId: string): Promise<HotelRoom> {
    const room = await this.roomRepository.findOne({
      where: { id: roomId, merchantId: hotelId, isAvailable: true },
    });

    if (!room) {
      throw new NotFoundException('Room not found or not available');
    }

    return room;
  }

  private validateDates(checkInDate: string, checkOutDate: string): void {
    const checkIn = new Date(checkInDate);
    const checkOut = new Date(checkOutDate);

    if (checkOut <= checkIn) {
      throw new BadRequestException('Check-out date must be after check-in date');
    }

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    if (checkIn < today) {
      throw new BadRequestException('Check-in date cannot be in the past');
    }
  }

  private validateGuests(adults: number, maxOccupancy: number): void {
    if (adults < 1) {
      throw new BadRequestException('At least one adult is required');
    }

    if (adults > maxOccupancy) {
      throw new BadRequestException(
        `Room capacity exceeded. Maximum occupancy: ${maxOccupancy}`,
      );
    }
  }

  private async ensureNoOverlap(
    roomId: string,
    checkInDate: string,
    checkOutDate: string,
    excludeBookingId?: string,
  ): Promise<void> {
    const qb = this.bookingRepository
      .createQueryBuilder('booking')
      .where('booking.roomId = :roomId', { roomId })
      .andWhere('booking.status NOT IN (:...excludedStatuses)', {
        excludedStatuses: [BookingStatus.CANCELLED],
      })
      .andWhere('booking.checkInDate < :checkOut', { checkOut: checkOutDate })
      .andWhere('booking.checkOutDate > :checkIn', { checkIn: checkInDate });

    if (excludeBookingId) {
      qb.andWhere('booking.id != :excludeBookingId', { excludeBookingId });
    }

    const overlapping = await qb.getCount();

    if (overlapping > 0) {
      throw new BadRequestException(
        'Room is not available for the selected dates',
      );
    }
  }

  private calculateNights(checkInDate: string, checkOutDate: string): number {
    const checkIn = new Date(checkInDate);
    const checkOut = new Date(checkOutDate);
    const diffMs = checkOut.getTime() - checkIn.getTime();
    return Math.round(diffMs / MS_PER_DAY);
  }
}
