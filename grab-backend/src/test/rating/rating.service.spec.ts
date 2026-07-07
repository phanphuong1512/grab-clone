import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { BadRequestException } from '@nestjs/common';
import { RatingService } from '../../modules/rating/rating.service';
import { Rating, RatingTargetType, RatingOrderType } from '../../database/entities/rating.entity';

describe('RatingService', () => {
  let service: RatingService;
  let ratingRepository: {
    create: jest.Mock;
    save: jest.Mock;
    findOne: jest.Mock;
    findAndCount: jest.Mock;
    createQueryBuilder: jest.Mock;
  };

  const mockQueryBuilder = {
    select: jest.fn().mockReturnThis(),
    addSelect: jest.fn().mockReturnThis(),
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    getRawOne: jest.fn(),
  };

  beforeEach(async () => {
    ratingRepository = {
      create: jest.fn(),
      save: jest.fn(),
      findOne: jest.fn(),
      findAndCount: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(mockQueryBuilder),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        RatingService,
        { provide: getRepositoryToken(Rating), useValue: ratingRepository },
      ],
    }).compile();

    service = module.get<RatingService>(RatingService);
  });

  describe('createRating', () => {
    it('should create a rating', async () => {
      const dto = {
        targetType: RatingTargetType.DRIVER,
        targetId: 'driver-1',
        score: 5,
        comment: 'Great ride!',
      };
      const rating = { id: '1', userId: 'user1', ...dto, photos: [], isFlagged: false };

      ratingRepository.create.mockReturnValue(rating);
      ratingRepository.save.mockResolvedValue(rating);

      const result = await service.createRating('user1', dto);

      expect(result).toEqual(rating);
    });

    it('should create a rating with order info', async () => {
      const dto = {
        targetType: RatingTargetType.MERCHANT,
        targetId: 'merchant-1',
        orderId: 'order-1',
        orderType: RatingOrderType.FOOD,
        score: 4,
      };
      const rating = { id: '1', userId: 'user1', ...dto, photos: [], isFlagged: false };

      ratingRepository.create.mockReturnValue(rating);
      ratingRepository.save.mockResolvedValue(rating);

      const result = await service.createRating('user1', dto);

      expect(result.orderType).toBe(RatingOrderType.FOOD);
    });

    it('should throw BadRequestException for invalid score', async () => {
      await expect(
        service.createRating('user1', {
          targetType: RatingTargetType.DRIVER,
          targetId: 'driver-1',
          score: 6,
        }),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('getRatings', () => {
    it('should return paginated ratings', async () => {
      const ratings = [{ id: '1', score: 5 }];
      ratingRepository.findAndCount.mockResolvedValue([ratings, 1]);

      const result = await service.getRatings(
        RatingTargetType.DRIVER,
        'driver-1',
        { page: 1, limit: 20 },
      );

      expect(result.data).toEqual(ratings);
      expect(result.total).toBe(1);
    });
  });

  describe('flagRating', () => {
    it('should flag a rating', async () => {
      const rating = { id: '1', isFlagged: false };
      ratingRepository.findOne.mockResolvedValue(rating);
      ratingRepository.save.mockResolvedValue({ ...rating, isFlagged: true });

      const result = await service.flagRating('1');

      expect(result.isFlagged).toBe(true);
    });

    it('should throw BadRequestException for non-existent rating', async () => {
      ratingRepository.findOne.mockResolvedValue(null);

      await expect(service.flagRating('1')).rejects.toThrow(BadRequestException);
    });
  });

  describe('getAverageRating', () => {
    it('should return average rating', async () => {
      mockQueryBuilder.getRawOne.mockResolvedValue({ average: '4.50', count: '10' });

      const result = await service.getAverageRating(RatingTargetType.DRIVER, 'driver-1');

      expect(result.average).toBe(4.5);
      expect(result.count).toBe(10);
    });

    it('should return 0 for no ratings', async () => {
      mockQueryBuilder.getRawOne.mockResolvedValue({ average: null, count: '0' });

      const result = await service.getAverageRating(RatingTargetType.DRIVER, 'driver-1');

      expect(result.average).toBe(0);
      expect(result.count).toBe(0);
    });
  });
});
