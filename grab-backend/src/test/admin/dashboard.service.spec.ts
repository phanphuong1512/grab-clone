import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { DashboardService } from '../../modules/admin/dashboard.service';
import { User } from '../../database/entities/user.entity';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { ExpressOrder } from '../../database/entities/express-order.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { RideRequest } from '../../database/entities/ride-request.entity';

describe('DashboardService', () => {
  let service: DashboardService;

  const createMockRepo = () => ({
    count: jest.fn().mockResolvedValue(0),
    createQueryBuilder: jest.fn().mockReturnValue({
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      select: jest.fn().mockReturnThis(),
      getCount: jest.fn().mockResolvedValue(0),
      getRawOne: jest.fn().mockResolvedValue({ sum: null }),
    }),
  });

  let userRepository: ReturnType<typeof createMockRepo>;
  let driverRepository: ReturnType<typeof createMockRepo>;
  let foodOrderRepository: ReturnType<typeof createMockRepo>;
  let expressOrderRepository: ReturnType<typeof createMockRepo>;
  let martOrderRepository: ReturnType<typeof createMockRepo>;
  let hotelBookingRepository: ReturnType<typeof createMockRepo>;
  let rideRequestRepository: ReturnType<typeof createMockRepo>;

  beforeEach(async () => {
    userRepository = createMockRepo();
    driverRepository = createMockRepo();
    foodOrderRepository = createMockRepo();
    expressOrderRepository = createMockRepo();
    martOrderRepository = createMockRepo();
    hotelBookingRepository = createMockRepo();
    rideRequestRepository = createMockRepo();

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        DashboardService,
        { provide: getRepositoryToken(User), useValue: userRepository },
        { provide: getRepositoryToken(Driver), useValue: driverRepository },
        { provide: getRepositoryToken(FoodOrder), useValue: foodOrderRepository },
        { provide: getRepositoryToken(ExpressOrder), useValue: expressOrderRepository },
        { provide: getRepositoryToken(MartOrder), useValue: martOrderRepository },
        { provide: getRepositoryToken(HotelBooking), useValue: hotelBookingRepository },
        { provide: getRepositoryToken(RideRequest), useValue: rideRequestRepository },
      ],
    }).compile();

    service = module.get<DashboardService>(DashboardService);
  });

  describe('getDashboard', () => {
    it('should return dashboard with active user count', async () => {
      userRepository.count.mockResolvedValue(150);

      const result = await service.getDashboard();

      expect(result.activeUsers).toBe(150);
      expect(userRepository.count).toHaveBeenCalledWith({ where: { isActive: true } });
    });

    it('should return dashboard with online driver count', async () => {
      driverRepository.count.mockResolvedValue(42);

      const result = await service.getDashboard();

      expect(result.onlineDrivers).toBe(42);
      expect(driverRepository.count).toHaveBeenCalledWith({
        where: { status: DriverStatus.ONLINE },
      });
    });

    it('should return all required metric fields', async () => {
      const result = await service.getDashboard();

      expect(result).toHaveProperty('activeUsers');
      expect(result).toHaveProperty('onlineDrivers');
      expect(result).toHaveProperty('activeOrders');
      expect(result).toHaveProperty('todayRevenue');
      expect(result).toHaveProperty('serviceBreakdown');
      expect(result.serviceBreakdown).toHaveProperty('ride');
      expect(result.serviceBreakdown).toHaveProperty('food');
      expect(result.serviceBreakdown).toHaveProperty('express');
      expect(result.serviceBreakdown).toHaveProperty('mart');
      expect(result.serviceBreakdown).toHaveProperty('hotel');
    });

    it('should aggregate active orders across all services', async () => {
      const createActiveQb = (count: number) => ({
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        select: jest.fn().mockReturnThis(),
        getCount: jest.fn().mockResolvedValue(count),
        getRawOne: jest.fn().mockResolvedValue({ sum: null }),
      });

      foodOrderRepository.createQueryBuilder.mockReturnValue(createActiveQb(10));
      expressOrderRepository.createQueryBuilder.mockReturnValue(createActiveQb(5));
      martOrderRepository.createQueryBuilder.mockReturnValue(createActiveQb(3));
      hotelBookingRepository.createQueryBuilder.mockReturnValue(createActiveQb(7));
      rideRequestRepository.createQueryBuilder.mockReturnValue(createActiveQb(8));

      const result = await service.getDashboard();

      expect(result.activeOrders).toBe(33);
    });

    it('should aggregate today revenue across all services', async () => {
      const createRevenueQb = (revenue: string | null) => {
        const qb = {
          where: jest.fn().mockReturnThis(),
          andWhere: jest.fn().mockReturnThis(),
          select: jest.fn().mockReturnThis(),
          getCount: jest.fn().mockResolvedValue(0),
          getRawOne: jest.fn().mockResolvedValue({ sum: revenue }),
        };
        return qb;
      };

      foodOrderRepository.createQueryBuilder.mockReturnValue(createRevenueQb('500'));
      expressOrderRepository.createQueryBuilder.mockReturnValue(createRevenueQb('200'));
      martOrderRepository.createQueryBuilder.mockReturnValue(createRevenueQb('300'));
      hotelBookingRepository.createQueryBuilder.mockReturnValue(createRevenueQb('1000'));
      rideRequestRepository.createQueryBuilder.mockReturnValue(createRevenueQb('150'));

      const result = await service.getDashboard();

      expect(result.todayRevenue).toBe(2150);
    });

    it('should return zero revenue when no paid orders', async () => {
      const result = await service.getDashboard();

      expect(result.todayRevenue).toBe(0);
    });
  });
});
