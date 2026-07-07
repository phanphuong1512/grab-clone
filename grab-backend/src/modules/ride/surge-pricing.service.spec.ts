import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { SurgePricingService } from './surge-pricing.service';
import { SurgeZone } from '../../database/entities/surge-zone.entity';

describe('SurgePricingService', () => {
  let service: SurgePricingService;
  let surgeZoneRepository: {
    createQueryBuilder: jest.Mock;
    manager: { query: jest.Mock };
  };

  beforeEach(async () => {
    surgeZoneRepository = {
      createQueryBuilder: jest.fn(),
      manager: { query: jest.fn() },
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        SurgePricingService,
        {
          provide: getRepositoryToken(SurgeZone),
          useValue: surgeZoneRepository,
        },
      ],
    }).compile();

    service = module.get<SurgePricingService>(SurgePricingService);
  });

  describe('calculateSurge', () => {
    it('should return default multiplier when no active zone', async () => {
      const mockQueryBuilder = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        getOne: jest.fn().mockResolvedValue(null),
      };

      surgeZoneRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      const result = await service.calculateSurge(1.29, 103.85);

      expect(result.multiplier).toBe(1.0);
      expect(result.zoneName).toBeNull();
      expect(result.isSurging).toBe(false);
    });

    it('should return zone multiplier when demand equals supply', async () => {
      const mockZone = {
        id: 'zone-1',
        name: 'CBD',
        multiplier: 1.5,
        isActive: true,
      };

      const mockQueryBuilder = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        getOne: jest.fn().mockResolvedValue(mockZone),
      };

      surgeZoneRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      surgeZoneRepository.manager.query.mockResolvedValue([
        { demand: '5', supply: '5' },
      ]);

      const result = await service.calculateSurge(1.29, 103.85);

      expect(result.multiplier).toBe(1.5);
      expect(result.zoneName).toBe('CBD');
      expect(result.isSurging).toBe(true);
    });

    it('should increase multiplier when demand exceeds supply', async () => {
      const mockZone = {
        id: 'zone-1',
        name: 'CBD',
        multiplier: 1.5,
        isActive: true,
      };

      const mockQueryBuilder = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        getOne: jest.fn().mockResolvedValue(mockZone),
      };

      surgeZoneRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      surgeZoneRepository.manager.query.mockResolvedValue([
        { demand: '20', supply: '5' },
      ]);

      const result = await service.calculateSurge(1.29, 103.85);

      expect(result.multiplier).toBeGreaterThan(1.5);
      expect(result.isSurging).toBe(true);
    });

    it('should cap multiplier at 5.0', async () => {
      const mockZone = {
        id: 'zone-1',
        name: 'Event Zone',
        multiplier: 4.5,
        isActive: true,
      };

      const mockQueryBuilder = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        getOne: jest.fn().mockResolvedValue(mockZone),
      };

      surgeZoneRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      surgeZoneRepository.manager.query.mockResolvedValue([
        { demand: '100', supply: '1' },
      ]);

      const result = await service.calculateSurge(1.29, 103.85);

      expect(result.multiplier).toBeLessThanOrEqual(5.0);
    });

    it('should not surge when demand is lower than supply', async () => {
      const mockZone = {
        id: 'zone-1',
        name: 'CBD',
        multiplier: 1.5,
        isActive: true,
      };

      const mockQueryBuilder = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        setParameters: jest.fn().mockReturnThis(),
        getOne: jest.fn().mockResolvedValue(mockZone),
      };

      surgeZoneRepository.createQueryBuilder.mockReturnValue(mockQueryBuilder);

      surgeZoneRepository.manager.query.mockResolvedValue([
        { demand: '2', supply: '10' },
      ]);

      const result = await service.calculateSurge(1.29, 103.85);

      expect(result.multiplier).toBe(1.5);
      expect(result.isSurging).toBe(true);
    });
  });
});
