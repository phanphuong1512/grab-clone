import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException } from '@nestjs/common';
import { FoodService } from './food.service';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';

describe('FoodService', () => {
  let service: FoodService;
  let merchantRepository: {
    findOne: jest.Mock;
    createQueryBuilder: jest.Mock;
  };

  const mockRestaurant: Partial<Merchant> = {
    id: 'merchant-1',
    merchantType: MerchantType.RESTAURANT,
    name: 'Test Restaurant',
    isActive: true,
    rating: 4.5,
    address: '123 Main St',
  };

  beforeEach(async () => {
    merchantRepository = {
      findOne: jest.fn(),
      createQueryBuilder: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        FoodService,
        {
          provide: getRepositoryToken(Merchant),
          useValue: merchantRepository,
        },
      ],
    }).compile();

    service = module.get<FoodService>(FoodService);
  });

  describe('getRestaurant', () => {
    it('should return a restaurant by ID', async () => {
      merchantRepository.findOne.mockResolvedValue(mockRestaurant);

      const result = await service.getRestaurant('merchant-1');

      expect(result).toEqual(mockRestaurant);
      expect(merchantRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'merchant-1', merchantType: MerchantType.RESTAURANT, isActive: true },
      });
    });

    it('should throw NotFoundException when restaurant not found', async () => {
      merchantRepository.findOne.mockResolvedValue(null);

      await expect(service.getRestaurant('nonexistent')).rejects.toThrow(NotFoundException);
    });
  });

  describe('getRestaurants', () => {
    it('should return paginated restaurants with basic query', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[mockRestaurant], 1]),
      };

      merchantRepository.createQueryBuilder.mockReturnValue(mockQb);

      const result = await service.getRestaurants({ page: 1, limit: 20 });

      expect(result).toEqual({ data: [mockRestaurant], total: 1 });
      expect(mockQb.where).toHaveBeenCalledWith(
        'merchant.merchantType = :type',
        { type: MerchantType.RESTAURANT },
      );
    });

    it('should apply search filter when provided', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      };

      merchantRepository.createQueryBuilder.mockReturnValue(mockQb);

      await service.getRestaurants({ search: 'Pizza', page: 1, limit: 20 });

      expect(mockQb.andWhere).toHaveBeenCalledWith(
        'merchant.name ILIKE :search',
        { search: '%Pizza%' },
      );
    });

    it('should apply minRating filter', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      };

      merchantRepository.createQueryBuilder.mockReturnValue(mockQb);

      await service.getRestaurants({ minRating: 4.0, page: 1, limit: 20 });

      expect(mockQb.andWhere).toHaveBeenCalledWith(
        'merchant.rating >= :minRating',
        { minRating: 4.0 },
      );
    });

    it('should apply geo search when location is provided', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[mockRestaurant], 1]),
      };

      merchantRepository.createQueryBuilder.mockReturnValue(mockQb);

      await service.getRestaurants({
        longitude: 103.8198,
        latitude: 1.3521,
        radius: 3000,
        page: 1,
        limit: 20,
      });

      expect(mockQb.addSelect).toHaveBeenCalled();
      expect(mockQb.andWhere).toHaveBeenCalledWith(
        expect.stringContaining('ST_DWithin'),
        expect.objectContaining({ lng: 103.8198, lat: 1.3521, radius: 3000 }),
      );
      expect(mockQb.orderBy).toHaveBeenCalledWith('distance', 'ASC');
    });
  });

  describe('searchRestaurants', () => {
    it('should search restaurants by query string', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getMany: jest.fn().mockResolvedValue([mockRestaurant]),
      };

      merchantRepository.createQueryBuilder.mockReturnValue(mockQb);

      const result = await service.searchRestaurants('Test');

      expect(result).toEqual([mockRestaurant]);
      expect(mockQb.andWhere).toHaveBeenCalledWith(
        'merchant.name ILIKE :query',
        { query: '%Test%' },
      );
    });

    it('should order by distance when location is provided', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getMany: jest.fn().mockResolvedValue([mockRestaurant]),
      };

      merchantRepository.createQueryBuilder.mockReturnValue(mockQb);

      await service.searchRestaurants('Test', { longitude: 103.8198, latitude: 1.3521 });

      expect(mockQb.addSelect).toHaveBeenCalled();
      expect(mockQb.orderBy).toHaveBeenCalledWith('distance', 'ASC');
    });
  });
});
