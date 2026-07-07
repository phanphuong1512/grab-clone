import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { SearchFiltersDto } from './dto';

const DEFAULT_RADIUS_KM = 5;

@Injectable()
export class SearchService {
  constructor(
    @InjectRepository(Merchant)
    private readonly merchantRepository: Repository<Merchant>,
  ) {}

  async searchRestaurants(filters: SearchFiltersDto): Promise<{ data: Merchant[]; total: number }> {
    return this.searchMerchants(MerchantType.RESTAURANT, filters);
  }

  async searchStores(filters: SearchFiltersDto): Promise<{ data: Merchant[]; total: number }> {
    return this.searchMerchants(MerchantType.STORE, filters);
  }

  async searchHotels(filters: SearchFiltersDto): Promise<{ data: Merchant[]; total: number }> {
    return this.searchMerchants(MerchantType.HOTEL, filters);
  }

  async searchProducts(
    query: string,
    storeId: string,
    filters: SearchFiltersDto,
  ): Promise<{ data: Array<{ id: string; name: string; merchantId: string }>; total: number }> {
    const { page = 1, limit = 20 } = filters;

    const qb = this.merchantRepository.manager
      .createQueryBuilder()
      .select(['mi.id', 'mi.name', 'mi.merchantId'])
      .from('menu_items', 'mi')
      .where('mi.merchantId = :storeId', { storeId });

    if (query) {
      qb.andWhere('mi.name ILIKE :query', { query: `%${query}%` });
    }

    const total = await qb.getCount();
    const data = await qb
      .offset((page - 1) * limit)
      .limit(limit)
      .getRawMany();

    return { data, total };
  }

  private async searchMerchants(
    merchantType: MerchantType,
    filters: SearchFiltersDto,
  ): Promise<{ data: Merchant[]; total: number }> {
    const { page = 1, limit = 20, query, lat, lng, radiusKm, minRating } = filters;

    const qb = this.merchantRepository
      .createQueryBuilder('merchant')
      .where('merchant.merchantType = :merchantType', { merchantType })
      .andWhere('merchant.isActive = :isActive', { isActive: true });

    if (query) {
      qb.andWhere('(merchant.name ILIKE :query OR merchant.description ILIKE :query)', {
        query: `%${query}%`,
      });
    }

    if (lat !== undefined && lng !== undefined) {
      const radius = (radiusKm ?? DEFAULT_RADIUS_KM) * 1000;
      qb.andWhere(
        'ST_DWithin(merchant.location::geography, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography, :radius)',
        { lat, lng, radius },
      );
    }

    if (minRating !== undefined) {
      qb.andWhere('merchant.rating >= :minRating', { minRating });
    }

    qb.orderBy('merchant.rating', 'DESC')
      .skip((page - 1) * limit)
      .take(limit);

    const [data, total] = await qb.getManyAndCount();

    return { data, total };
  }
}
