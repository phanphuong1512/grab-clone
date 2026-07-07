import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Store } from '../../database/entities/store.entity';
import { ProductCategory } from '../../database/entities/product-category.entity';
import { Product } from '../../database/entities/product.entity';
import { StoreQueryDto } from './dto/store-query.dto';

@Injectable()
export class StoreService {
  constructor(
    @InjectRepository(Store)
    private readonly storeRepo: Repository<Store>,
    @InjectRepository(ProductCategory)
    private readonly categoryRepo: Repository<ProductCategory>,
    @InjectRepository(Product)
    private readonly productRepo: Repository<Product>,
  ) {}

  async getStores(query: StoreQueryDto) {
    const { storeType, lat, lng, radiusKm = 5, search, page = 1, limit = 20 } = query;
    const qb = this.storeRepo.createQueryBuilder('store').where('store.isActive = :active', { active: true });

    if (storeType) {
      qb.andWhere('store.storeType = :storeType', { storeType });
    }

    if (search) {
      qb.andWhere('(store.name ILIKE :search OR store.description ILIKE :search)', { search: `%${search}%` });
    }

    if (lat != null && lng != null) {
      qb.addSelect(
        `ST_DWithin(store.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography, :radius)`,
      );
      qb.setParameter('lng', lng);
      qb.setParameter('lat', lat);
      qb.setParameter('radius', radiusKm * 1000);
      qb.orderBy(
        `ST_Distance(store.location, ST_SetSRID(ST_MakePoint(:lng2, :lat2), 4326)::geography)`,
        'ASC',
      );
      qb.setParameter('lng2', lng);
      qb.setParameter('lat2', lat);
    } else {
      qb.orderBy('store.rating', 'DESC');
    }

    const skip = (page - 1) * limit;
    const [items, total] = await qb.skip(skip).take(limit).getManyAndCount();
    return { items, total, page, limit };
  }

  async getStore(id: string): Promise<Store> {
    const store = await this.storeRepo.findOne({ where: { id } });
    if (!store) throw new NotFoundException('Store not found');
    return store;
  }

  async getStoreProducts(storeId: string, categoryFilter?: string) {
    const store = await this.getStore(storeId);
    const qb = this.productRepo.createQueryBuilder('product')
      .leftJoinAndSelect('product.category', 'category')
      .where('product.storeId = :storeId', { storeId })
      .andWhere('product.isAvailable = :available', { available: true })
      .orderBy('category.sortOrder', 'ASC')
      .addOrderBy('product.name', 'ASC');

    if (categoryFilter) {
      qb.andWhere('category.id = :categoryId', { categoryId: categoryFilter });
    }

    const products = await qb.getMany();
    return { store, products };
  }
}
