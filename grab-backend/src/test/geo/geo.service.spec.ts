import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { GeoService } from '../../modules/geo/geo.service';
import { ServiceZone } from '../../database/entities/service-zone.entity';

describe('GeoService', () => {
  let service: GeoService;
  let serviceZoneRepository: {
    createQueryBuilder: jest.Mock;
    manager: { createQueryBuilder: jest.Mock };
  };

  const mockQueryBuilder = {
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    getCount: jest.fn(),
  };

  const mockManagerQueryBuilder = {
    select: jest.fn().mockReturnThis(),
    from: jest.fn().mockReturnThis(),
    where: jest.fn().mockReturnThis(),
    getRawMany: jest.fn(),
  };

  beforeEach(async () => {
    serviceZoneRepository = {
      createQueryBuilder: jest.fn().mockReturnValue(mockQueryBuilder),
      manager: {
        createQueryBuilder: jest.fn().mockReturnValue(mockManagerQueryBuilder),
      },
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        GeoService,
        { provide: getRepositoryToken(ServiceZone), useValue: serviceZoneRepository },
      ],
    }).compile();

    service = module.get<GeoService>(GeoService);
  });

  describe('geocode', () => {
    it('should return stub coordinates', async () => {
      const result = await service.geocode('123 Main St');

      expect(result.lat).toBe(0);
      expect(result.lng).toBe(0);
    });
  });

  describe('reverseGeocode', () => {
    it('should return stub address', async () => {
      const result = await service.reverseGeocode(1.35, 103.82);

      expect(result).toBe('Unknown address');
    });
  });

  describe('calculateDistance', () => {
    it('should calculate distance between two points using Haversine', () => {
      // Singapore to Kuala Lumpur ~316 km
      const distance = service.calculateDistance(1.3521, 103.8198, 3.139, 101.6869);

      expect(distance).toBeGreaterThan(300);
      expect(distance).toBeLessThan(330);
    });

    it('should return 0 for same point', () => {
      const distance = service.calculateDistance(1.3521, 103.8198, 1.3521, 103.8198);

      expect(distance).toBeCloseTo(0, 5);
    });

    it('should calculate short distances correctly', () => {
      // ~1.1km between two nearby points in Singapore
      const distance = service.calculateDistance(1.3521, 103.8198, 1.36, 103.82);

      expect(distance).toBeGreaterThan(0.5);
      expect(distance).toBeLessThan(2);
    });

    it('should be symmetric', () => {
      const dist1 = service.calculateDistance(1.3521, 103.8198, 3.139, 101.6869);
      const dist2 = service.calculateDistance(3.139, 101.6869, 1.3521, 103.8198);

      expect(dist1).toBeCloseTo(dist2, 5);
    });
  });

  describe('isWithinZone', () => {
    it('should return true when point is within zone', async () => {
      mockQueryBuilder.getCount.mockResolvedValue(1);

      const result = await service.isWithinZone(1.3521, 103.8198, 'zone-1');

      expect(result).toBe(true);
    });

    it('should return false when point is outside zone', async () => {
      mockQueryBuilder.getCount.mockResolvedValue(0);

      const result = await service.isWithinZone(1.3521, 103.8198, 'zone-1');

      expect(result).toBe(false);
    });
  });

  describe('findNearby', () => {
    it('should find nearby merchants', async () => {
      const merchants = [{ id: '1', name: 'Restaurant' }];
      mockManagerQueryBuilder.getRawMany.mockResolvedValue(merchants);

      const result = await service.findNearby(1.3521, 103.8198, 5, 'merchant');

      expect(result).toEqual(merchants);
    });

    it('should find nearby drivers', async () => {
      mockManagerQueryBuilder.getRawMany.mockResolvedValue([]);

      const result = await service.findNearby(1.3521, 103.8198, 3, 'driver');

      expect(result).toEqual([]);
    });

    it('should return empty for unknown entity type', async () => {
      const result = await service.findNearby(1.3521, 103.8198, 5, 'unknown');

      expect(result).toEqual([]);
    });

    it('should convert radius from km to meters', async () => {
      mockManagerQueryBuilder.getRawMany.mockResolvedValue([]);

      await service.findNearby(1.3521, 103.8198, 5, 'merchant');

      expect(mockManagerQueryBuilder.where).toHaveBeenCalledWith(
        expect.stringContaining('ST_DWithin'),
        expect.objectContaining({ radius: 5000 }),
      );
    });
  });
});
