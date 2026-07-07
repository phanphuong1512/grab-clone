import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { SearchService } from '../../modules/search/search.service';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';

describe('SearchService', () => {
  let service: SearchService;
  let merchantRepository: {
    createQueryBuilder: jest.Mock;
    manager: { createQueryBuilder: jest.Mock };
  };

  let mockQueryBuilder: Record<string, jest.Mock>;
  let mockManagerQueryBuilder: Record<string, jest.Mock>;

  beforeEach(async () => {
    mockQueryBuilder = {
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      orderBy: jest.fn().mockReturnThis(),
      skip: jest.fn().mockReturnThis(),
      take: jest.fn().mockReturnThis(),
      getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      select: jest.fn().mockReturnThis(),
      from: jest.fn().mockReturnThis(),
      offset: jest.fn().mockReturnThis(),
      limit: jest.fn().mockReturnThis(),
      getRawMany: jest.fn().mockResolvedValue([]),
      getCount: jest.fn().mockResolvedValue(0),
    };

    mockManagerQueryBuilder = {
      select: jest.fn().mockReturnThis(),
      from: jest.fn().mockReturnThis(),
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      offset: jest.fn().mockReturnThis(),
      limit: jest.fn().mockReturnThis(),
      getRawMany: jest.fn().mockResolvedValue([]),
      getCount: jest.fn().mockResolvedValue(0),
    };

    merchantRepository = {
      createQueryBuilder: jest.fn().mockReturnValue(mockQueryBuilder),
      manager: {
        createQueryBuilder: jest.fn().mockReturnValue(mockManagerQueryBuilder),
      },
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        SearchService,
        { provide: getRepositoryToken(Merchant), useValue: merchantRepository },
      ],
    }).compile();

    service = module.get<SearchService>(SearchService);
  });

  describe('searchRestaurants', () => {
    it('should search restaurants by text query', async () => {
      const restaurants = [{ id: '1', name: 'Pizza Place' }];
      (mockQueryBuilder.getManyAndCount as jest.Mock).mockResolvedValue([restaurants, 1]);

      const result = await service.searchRestaurants({ page: 1, limit: 20, query: 'pizza' });

      expect(result.data).toEqual(restaurants);
      expect(result.total).toBe(1);
      expect(mockQueryBuilder.where).toHaveBeenCalledWith(
        'merchant.merchantType = :merchantType',
        { merchantType: MerchantType.RESTAURANT },
      );
    });

    it('should search with geo filtering', async () => {
      await service.searchRestaurants({
        page: 1,
        limit: 20,
        lat: 1.3521,
        lng: 103.8198,
        radiusKm: 3,
      });

      expect(mockQueryBuilder.andWhere).toHaveBeenCalledWith(
        expect.stringContaining('ST_DWithin'),
        expect.objectContaining({ lat: 1.3521, lng: 103.8198, radius: 3000 }),
      );
    });

    it('should search with minimum rating filter', async () => {
      await service.searchRestaurants({ page: 1, limit: 20, minRating: 4 });

      expect(mockQueryBuilder.andWhere).toHaveBeenCalledWith(
        'merchant.rating >= :minRating',
        { minRating: 4 },
      );
    });

    it('should use default radius of 5km', async () => {
      await service.searchRestaurants({ page: 1, limit: 20, lat: 1.35, lng: 103.82 });

      expect(mockQueryBuilder.andWhere).toHaveBeenCalledWith(
        expect.stringContaining('ST_DWithin'),
        expect.objectContaining({ radius: 5000 }),
      );
    });
  });

  describe('searchStores', () => {
    it('should search stores', async () => {
      await service.searchStores({ page: 1, limit: 20 });

      expect(mockQueryBuilder.where).toHaveBeenCalledWith(
        'merchant.merchantType = :merchantType',
        { merchantType: MerchantType.STORE },
      );
    });
  });

  describe('searchHotels', () => {
    it('should search hotels', async () => {
      await service.searchHotels({ page: 1, limit: 20 });

      expect(mockQueryBuilder.where).toHaveBeenCalledWith(
        'merchant.merchantType = :merchantType',
        { merchantType: MerchantType.HOTEL },
      );
    });
  });

  describe('searchProducts', () => {
    it('should search products within a store', async () => {
      (mockManagerQueryBuilder.getCount as jest.Mock).mockResolvedValue(1);
      (mockManagerQueryBuilder.getRawMany as jest.Mock).mockResolvedValue([
        { id: '1', name: 'Nasi Lemak', merchantId: 'store-1' },
      ]);

      const result = await service.searchProducts('nasi', 'store-1', { page: 1, limit: 20 });

      expect(result.data).toHaveLength(1);
      expect(result.total).toBe(1);
    });

    it('should search products without text query', async () => {
      const result = await service.searchProducts('', 'store-1', { page: 1, limit: 20 });

      expect(result.total).toBe(0);
    });
  });
});
