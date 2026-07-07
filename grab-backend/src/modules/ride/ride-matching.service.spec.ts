import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { RideMatchingService } from './ride-matching.service';
import { Driver } from '../../database/entities/driver.entity';
import { RideType } from '../../database/entities/ride-request.entity';

describe('RideMatchingService', () => {
  let service: RideMatchingService;
  let driverRepository: { createQueryBuilder: jest.Mock };

  beforeEach(async () => {
    driverRepository = {
      createQueryBuilder: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        RideMatchingService,
        { provide: getRepositoryToken(Driver), useValue: driverRepository },
      ],
    }).compile();

    service = module.get<RideMatchingService>(RideMatchingService);
  });

  describe('findNearestDriver', () => {
    it('should return the best scored driver', async () => {
      const mockDrivers = [
        { id: 'driver-1', rating: 4.8, distance: 500 },
        { id: 'driver-2', rating: 4.5, distance: 300 },
      ];

      const mockQueryBuilder = {
        select: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue(mockDrivers),
      };

      driverRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      const result = await service.findNearestDriver(1.29, 103.85, RideType.STANDARD);

      expect(result).not.toBeNull();
      expect(result!.driverId).toBe('driver-2');
      expect(result!.distanceKm).toBeCloseTo(0.3);
      expect(result!.rating).toBe(4.5);
      expect(result!.score).toBeGreaterThan(0);
    });

    it('should return null when no drivers found', async () => {
      const mockQueryBuilder = {
        select: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([]),
      };

      driverRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      const result = await service.findNearestDriver(1.29, 103.85, RideType.STANDARD);

      expect(result).toBeNull();
    });

    it('should expand search radius when no drivers in initial radius', async () => {
      let callCount = 0;

      const mockQueryBuilder = {
        select: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockImplementation(() => {
          callCount++;
          if (callCount <= 1) {
            return Promise.resolve([]);
          }
          return Promise.resolve([
            { id: 'driver-1', rating: 4.5, distance: 8000 },
          ]);
        }),
      };

      driverRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      const result = await service.findNearestDriver(1.29, 103.85, RideType.STANDARD);

      expect(result).not.toBeNull();
      expect(result!.driverId).toBe('driver-1');
      expect(callCount).toBe(2);
    });

    it('should prefer closer driver with similar rating', async () => {
      const mockDrivers = [
        { id: 'driver-far', rating: 4.9, distance: 4000 },
        { id: 'driver-close', rating: 4.7, distance: 200 },
      ];

      const mockQueryBuilder = {
        select: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue(mockDrivers),
      };

      driverRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      const result = await service.findNearestDriver(1.29, 103.85, RideType.STANDARD);

      expect(result).not.toBeNull();
      expect(result!.driverId).toBe('driver-close');
    });
  });
});
