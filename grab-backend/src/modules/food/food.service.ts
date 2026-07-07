import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { RestaurantQueryDto } from './dto/restaurant-query.dto';

const SEARCH_RADIUS_METERS = 5000;

@Injectable()
export class FoodService {
  constructor(
    @InjectRepository(Merchant)
    private readonly merchantRepository: Repository<Merchant>,
  ) {}

  async getRestaurants(query: RestaurantQueryDto): Promise<{ data: Merchant[]; total: number }> {
    const {
      search,
      cuisine,
      minRating,
      maxDeliveryTime,
      priceRangeMin,
      priceRangeMax,
      dietary,
      longitude,
      latitude,
      radius,
      page = 1,
      limit = 20,
    } = query;

    const qb = this.merchantRepository
      .createQueryBuilder('merchant')
      .where('merchant.merchantType = :type', { type: MerchantType.RESTAURANT })
      .andWhere('merchant.isActive = :active', { active: true });

    if (search) {
      qb.andWhere('merchant.name ILIKE :search', { search: `%${search}%` });
    }

    if (cuisine) {
      qb.andWhere("merchant.operatingHours->>'cuisine' ILIKE :cuisine", {
        cuisine: `%${cuisine}%`,
      });
    }

    if (minRating !== undefined) {
      qb.andWhere('merchant.rating >= :minRating', { minRating });
    }

    if (maxDeliveryTime !== undefined) {
      qb.andWhere("(merchant.operatingHours->>'estimatedDeliveryMins')::int <= :maxDeliveryTime", {
        maxDeliveryTime,
      });
    }

    if (priceRangeMin !== undefined) {
      qb.andWhere("(merchant.operatingHours->>'priceLevel')::int >= :priceRangeMin", {
        priceRangeMin,
      });
    }

    if (priceRangeMax !== undefined) {
      qb.andWhere("(merchant.operatingHours->>'priceLevel')::int <= :priceRangeMax", {
        priceRangeMax,
      });
    }

    if (dietary) {
      qb.andWhere("merchant.operatingHours->'dietaryOptions' ? :dietary", { dietary });
    }

    if (longitude !== undefined && latitude !== undefined) {
      const searchRadius = radius ?? SEARCH_RADIUS_METERS;
      qb.addSelect(
        `ST_Distance(merchant.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography)`,
        'distance',
      );
      qb.andWhere(
        `ST_DWithin(merchant.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography, :radius)`,
        { lng: longitude, lat: latitude, radius: searchRadius },
      );
      qb.orderBy('distance', 'ASC');
      qb.setParameters({ lng: longitude, lat: latitude, radius: searchRadius });
    } else {
      qb.orderBy('merchant.rating', 'DESC');
    }

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  async getRestaurant(id: string): Promise<Merchant> {
    const restaurant = await this.merchantRepository.findOne({
      where: { id, merchantType: MerchantType.RESTAURANT, isActive: true },
    });

    if (!restaurant) {
      throw new NotFoundException('Restaurant not found');
    }

    return restaurant;
  }

  async searchRestaurants(query: string, location?: { longitude: number; latitude: number }): Promise<Merchant[]> {
    const qb = this.merchantRepository
      .createQueryBuilder('merchant')
      .where('merchant.merchantType = :type', { type: MerchantType.RESTAURANT })
      .andWhere('merchant.isActive = :active', { active: true })
      .andWhere('merchant.name ILIKE :query', { query: `%${query}%` });

    if (location) {
      qb.addSelect(
        `ST_Distance(merchant.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography)`,
        'distance',
      );
      qb.setParameters({ lng: location.longitude, lat: location.latitude });
      qb.orderBy('distance', 'ASC');
    } else {
      qb.orderBy('merchant.rating', 'DESC');
    }

    return qb.limit(20).getMany();
  }
}
