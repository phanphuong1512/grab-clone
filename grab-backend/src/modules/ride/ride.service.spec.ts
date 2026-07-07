import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { RideService } from './ride.service';
import {
  RideRequest,
  RideRequestStatus,
  RideType,
} from '../../database/entities/ride-request.entity';
import { RideTrip, PaymentStatus } from '../../database/entities/ride-trip.entity';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { RideMatchingService } from './ride-matching.service';
import { SurgePricingService } from './surge-pricing.service';
import { WebsocketGateway } from '../../websocket/websocket.gateway';

describe('RideService', () => {
  let service: RideService;
  let rideRequestRepository: {
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
    findAndCount: jest.Mock;
  };
  let rideTripRepository: {
    create: jest.Mock;
    save: jest.Mock;
  };
  let driverRepository: {
    findOne: jest.Mock;
    save: jest.Mock;
  };
  let matchingService: { findNearestDriver: jest.Mock };
  let surgeService: { calculateSurge: jest.Mock };
  let websocketGateway: { sendToUser: jest.Mock; sendToRoom: jest.Mock };

  const mockRide = {
    id: 'ride-1',
    customerId: 'customer-1',
    driverId: undefined as unknown as string,
    customer: undefined,
    driver: undefined,
    status: RideRequestStatus.PENDING,
    rideType: RideType.STANDARD,
    pickupLocation: 'POINT(103.85 1.29)',
    pickupAddress: 'Orchard Road',
    dropoffLocation: 'POINT(103.99 1.35)',
    dropoffAddress: 'Changi Airport',
    stops: [],
    estimatedFare: 15.0,
    actualFare: null as unknown as number,
    distanceKm: 12.5,
    durationMin: 25,
    surgeMultiplier: 1.0,
    paymentMethod: null as unknown as string,
    notes: null as unknown as string,
    matchedAt: null as unknown as Date,
    startedAt: null as unknown as Date,
    completedAt: null as unknown as Date,
    cancelledAt: null as unknown as Date,
    createdAt: new Date('2026-07-07T10:00:00Z'),
    updatedAt: new Date('2026-07-07T10:00:00Z'),
  };

  beforeEach(async () => {
    rideRequestRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      findAndCount: jest.fn(),
    };

    rideTripRepository = {
      create: jest.fn(),
      save: jest.fn(),
    };

    driverRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
    };

    matchingService = {
      findNearestDriver: jest.fn(),
    };

    surgeService = {
      calculateSurge: jest.fn().mockResolvedValue({
        multiplier: 1.0,
        zoneName: null,
        isSurging: false,
      }),
    };

    websocketGateway = {
      sendToUser: jest.fn(),
      sendToRoom: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        RideService,
        { provide: getRepositoryToken(RideRequest), useValue: rideRequestRepository },
        { provide: getRepositoryToken(RideTrip), useValue: rideTripRepository },
        { provide: getRepositoryToken(Driver), useValue: driverRepository },
        { provide: RideMatchingService, useValue: matchingService },
        { provide: SurgePricingService, useValue: surgeService },
        { provide: WebsocketGateway, useValue: websocketGateway },
      ],
    }).compile();

    service = module.get<RideService>(RideService);
  });

  describe('createRequest', () => {
    it('should create a ride request successfully', async () => {
      const dto = {
        pickupLat: 1.29,
        pickupLng: 103.85,
        pickupAddress: 'Orchard Road',
        dropoffLat: 1.35,
        dropoffLng: 103.99,
        dropoffAddress: 'Changi Airport',
        rideType: RideType.STANDARD,
      };

      rideRequestRepository.create.mockReturnValue(mockRide);
      rideRequestRepository.save.mockResolvedValue(mockRide);

      const result = await service.createRequest('customer-1', dto);

      expect(result).toHaveProperty('id', 'ride-1');
      expect(result).toHaveProperty('status', RideRequestStatus.PENDING);
      expect(result).toHaveProperty('customerId', 'customer-1');
      expect(rideRequestRepository.save).toHaveBeenCalled();
    });

    it('should include stops when provided', async () => {
      const dto = {
        pickupLat: 1.29,
        pickupLng: 103.85,
        pickupAddress: 'Orchard Road',
        dropoffLat: 1.35,
        dropoffLng: 103.99,
        dropoffAddress: 'Changi Airport',
        rideType: RideType.STANDARD,
        stops: [{ lat: 1.31, lng: 103.9, address: 'Marina Bay' }],
      };

      rideRequestRepository.create.mockReturnValue({ ...mockRide, stops: dto.stops });
      rideRequestRepository.save.mockResolvedValue({ ...mockRide, stops: dto.stops });

      const result = await service.createRequest('customer-1', dto);

      expect(result.stops).toHaveLength(1);
    });
  });

  describe('acceptRide', () => {
    it('should accept a pending ride', async () => {
      const matchedRide = {
        ...mockRide,
        driverId: 'driver-1',
        status: RideRequestStatus.MATCHED,
        matchedAt: new Date(),
      };

      rideRequestRepository.findOne.mockResolvedValue(mockRide);
      rideRequestRepository.save.mockResolvedValue(matchedRide);
      driverRepository.findOne.mockResolvedValue({
        id: 'driver-1',
        status: DriverStatus.ONLINE,
      });

      const result = await service.acceptRide('ride-1', 'driver-1');

      expect(result.status).toBe(RideRequestStatus.MATCHED);
      expect(result.driverId).toBe('driver-1');
    });

    it('should throw if ride is not pending', async () => {
      rideRequestRepository.findOne.mockResolvedValue({
        ...mockRide,
        status: RideRequestStatus.MATCHED,
      });

      await expect(
        service.acceptRide('ride-1', 'driver-1'),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if driver is not online', async () => {
      rideRequestRepository.findOne.mockResolvedValue(mockRide);
      driverRepository.findOne.mockResolvedValue({
        id: 'driver-1',
        status: DriverStatus.OFFLINE,
      });

      await expect(
        service.acceptRide('ride-1', 'driver-1'),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('completeTrip', () => {
    it('should complete an in-progress trip', async () => {
      const inProgressRide = {
        ...mockRide,
        driverId: 'driver-1',
        status: RideRequestStatus.IN_PROGRESS,
        startedAt: new Date(Date.now() - 25 * 60 * 1000),
      };
      const completedRide = {
        ...inProgressRide,
        status: RideRequestStatus.COMPLETED,
        actualFare: 15.0,
        completedAt: new Date(),
      };

      rideRequestRepository.findOne.mockResolvedValue(inProgressRide);
      rideRequestRepository.save.mockResolvedValue(completedRide);
      rideTripRepository.create.mockReturnValue({});
      rideTripRepository.save.mockResolvedValue({});
      driverRepository.findOne.mockResolvedValue({
        id: 'driver-1',
        status: DriverStatus.BUSY,
        totalTrips: 10,
        totalEarnings: 100,
      });

      const result = await service.completeTrip('ride-1', 'driver-1');

      expect(result.status).toBe(RideRequestStatus.COMPLETED);
      expect(rideTripRepository.save).toHaveBeenCalled();
    });

    it('should throw if ride is not in progress', async () => {
      rideRequestRepository.findOne.mockResolvedValue({
        ...mockRide,
        status: RideRequestStatus.MATCHED,
        driverId: 'driver-1',
      });

      await expect(
        service.completeTrip('ride-1', 'driver-1'),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if driver is not assigned', async () => {
      rideRequestRepository.findOne.mockResolvedValue({
        ...mockRide,
        status: RideRequestStatus.IN_PROGRESS,
        driverId: 'driver-other',
      });

      await expect(
        service.completeTrip('ride-1', 'driver-1'),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('cancelRide', () => {
    it('should cancel a pending ride', async () => {
      const cancelledRide = {
        ...mockRide,
        status: RideRequestStatus.CANCELLED,
        cancelledAt: new Date(),
      };

      rideRequestRepository.findOne.mockResolvedValue(mockRide);
      rideRequestRepository.save.mockResolvedValue(cancelledRide);

      const result = await service.cancelRide('ride-1', 'customer-1', 'Changed mind');

      expect(result.status).toBe(RideRequestStatus.CANCELLED);
    });

    it('should free driver when cancelling a matched ride', async () => {
      const matchedRide = {
        ...mockRide,
        driverId: 'driver-1',
        status: RideRequestStatus.MATCHED,
      };

      rideRequestRepository.findOne.mockResolvedValue(matchedRide);
      rideRequestRepository.save.mockResolvedValue({
        ...matchedRide,
        status: RideRequestStatus.CANCELLED,
      });
      driverRepository.findOne.mockResolvedValue({
        id: 'driver-1',
        status: DriverStatus.BUSY,
      });

      await service.cancelRide('ride-1', 'customer-1');

      expect(driverRepository.save).toHaveBeenCalledWith(
        expect.objectContaining({ status: DriverStatus.ONLINE }),
      );
    });

    it('should throw if ride is already completed', async () => {
      rideRequestRepository.findOne.mockResolvedValue({
        ...mockRide,
        status: RideRequestStatus.COMPLETED,
      });

      await expect(
        service.cancelRide('ride-1', 'customer-1'),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if user is not part of the ride', async () => {
      rideRequestRepository.findOne.mockResolvedValue(mockRide);

      await expect(
        service.cancelRide('ride-1', 'other-user'),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('getRequest', () => {
    it('should return ride details', async () => {
      rideRequestRepository.findOne.mockResolvedValue(mockRide);

      const result = await service.getRequest('ride-1');

      expect(result.id).toBe('ride-1');
      expect(result.pickupAddress).toBe('Orchard Road');
    });

    it('should throw if ride not found', async () => {
      rideRequestRepository.findOne.mockResolvedValue(null);

      await expect(service.getRequest('nonexistent')).rejects.toThrow(
        NotFoundException,
      );
    });
  });
});
