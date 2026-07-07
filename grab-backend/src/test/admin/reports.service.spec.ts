import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { ReportsService } from '../../modules/admin/reports.service';
import { ReportGroupBy } from '../../modules/admin/dto/report-query.dto';
import { User } from '../../database/entities/user.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { ExpressOrder } from '../../database/entities/express-order.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { RideRequest } from '../../database/entities/ride-request.entity';

describe('ReportsService', () => {
  let service: ReportsService;

  const createMockRepo = () => ({
    createQueryBuilder: jest.fn().mockReturnValue({
      select: jest.fn().mockReturnThis(),
      addSelect: jest.fn().mockReturnThis(),
      innerJoin: jest.fn().mockReturnThis(),
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      groupBy: jest.fn().mockReturnThis(),
      orderBy: jest.fn().mockReturnThis(),
      limit: jest.fn().mockReturnThis(),
      getRawMany: jest.fn().mockResolvedValue([]),
      getRawOne: jest.fn().mockResolvedValue(null),
      getCount: jest.fn().mockResolvedValue(0),
    }),
    count: jest.fn().mockResolvedValue(0),
    manager: {
      createQueryBuilder: jest.fn().mockReturnValue({
        select: jest.fn().mockReturnThis(),
        from: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([]),
      }),
    },
  });

  let userRepository: ReturnType<typeof createMockRepo>;
  let foodOrderRepository: ReturnType<typeof createMockRepo>;
  let expressOrderRepository: ReturnType<typeof createMockRepo>;
  let martOrderRepository: ReturnType<typeof createMockRepo>;
  let hotelBookingRepository: ReturnType<typeof createMockRepo>;
  let rideRequestRepository: ReturnType<typeof createMockRepo>;

  beforeEach(async () => {
    userRepository = createMockRepo();
    foodOrderRepository = createMockRepo();
    expressOrderRepository = createMockRepo();
    martOrderRepository = createMockRepo();
    hotelBookingRepository = createMockRepo();
    rideRequestRepository = createMockRepo();

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ReportsService,
        { provide: getRepositoryToken(User), useValue: userRepository },
        { provide: getRepositoryToken(FoodOrder), useValue: foodOrderRepository },
        { provide: getRepositoryToken(ExpressOrder), useValue: expressOrderRepository },
        { provide: getRepositoryToken(MartOrder), useValue: martOrderRepository },
        { provide: getRepositoryToken(HotelBooking), useValue: hotelBookingRepository },
        { provide: getRepositoryToken(RideRequest), useValue: rideRequestRepository },
      ],
    }).compile();

    service = module.get<ReportsService>(ReportsService);
  });

  describe('getRevenueReport', () => {
    it('should return revenue data with total', async () => {
      const mockDate = '2026-07-01T00:00:00.000Z';
      const createRevenueQb = (rows: Array<{ date: string; revenue: number | string }>) => ({
        select: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        groupBy: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue(rows),
      });

      foodOrderRepository.createQueryBuilder.mockReturnValue(
        createRevenueQb([{ date: mockDate, revenue: '500' }]),
      );
      expressOrderRepository.createQueryBuilder.mockReturnValue(createRevenueQb([]));
      martOrderRepository.createQueryBuilder.mockReturnValue(createRevenueQb([]));
      hotelBookingRepository.createQueryBuilder.mockReturnValue(
        createRevenueQb([{ date: mockDate, revenue: '300' }]),
      );
      rideRequestRepository.createQueryBuilder.mockReturnValue(createRevenueQb([]));

      const result = await service.getRevenueReport(ReportGroupBy.DAY);

      expect(result).toHaveProperty('data');
      expect(result).toHaveProperty('total');
      expect(result.total).toBe(800);
      expect(result.data.length).toBe(1);
    });

    it('should return empty data when no orders exist', async () => {
      const result = await service.getRevenueReport(ReportGroupBy.DAY);

      expect(result.data).toEqual([]);
      expect(result.total).toBe(0);
    });

    it('should merge revenue across services by date', async () => {
      const mockDate = '2026-07-01T00:00:00.000Z';
      const createRevenueQb = (rows: Array<{ date: string; revenue: number | string }>) => ({
        select: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        groupBy: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue(rows),
      });

      foodOrderRepository.createQueryBuilder.mockReturnValue(
        createRevenueQb([{ date: mockDate, revenue: '100' }]),
      );
      expressOrderRepository.createQueryBuilder.mockReturnValue(
        createRevenueQb([{ date: mockDate, revenue: '200' }]),
      );
      martOrderRepository.createQueryBuilder.mockReturnValue(
        createRevenueQb([{ date: mockDate, revenue: '150' }]),
      );
      hotelBookingRepository.createQueryBuilder.mockReturnValue(createRevenueQb([]));
      rideRequestRepository.createQueryBuilder.mockReturnValue(createRevenueQb([]));

      const result = await service.getRevenueReport(ReportGroupBy.DAY);

      expect(result.data).toHaveLength(1);
      expect(result.data[0].revenue).toBe(450);
      expect(result.total).toBe(450);
    });
  });

  describe('getUserGrowthReport', () => {
    it('should return user growth data', async () => {
      const mockDate = '2026-07-01T00:00:00.000Z';
      const growthQb = {
        select: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        groupBy: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([{ date: mockDate, newUsers: '10' }]),
        getCount: jest.fn().mockResolvedValue(50),
      };
      userRepository.createQueryBuilder.mockReturnValue(growthQb);

      const result = await service.getUserGrowthReport(ReportGroupBy.DAY);

      expect(result.data).toHaveLength(1);
      expect(result.data[0].newUsers).toBe(10);
      expect(result.data[0].totalUsers).toBe(60);
    });

    it('should return empty data when no users in range', async () => {
      const result = await service.getUserGrowthReport(ReportGroupBy.DAY);

      expect(result.data).toEqual([]);
    });
  });

  describe('getOrderVolumeReport', () => {
    it('should return order volume breakdown', async () => {
      const mockDate = '2026-07-01T00:00:00.000Z';
      const createCountQb = (rows: Array<{ date: string; count: string }>) => ({
        select: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        groupBy: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue(rows),
      });

      foodOrderRepository.createQueryBuilder.mockReturnValue(
        createCountQb([{ date: mockDate, count: '5' }]),
      );
      expressOrderRepository.createQueryBuilder.mockReturnValue(
        createCountQb([{ date: mockDate, count: '3' }]),
      );
      martOrderRepository.createQueryBuilder.mockReturnValue(createCountQb([]));
      hotelBookingRepository.createQueryBuilder.mockReturnValue(createCountQb([]));
      rideRequestRepository.createQueryBuilder.mockReturnValue(
        createCountQb([{ date: mockDate, count: '2' }]),
      );

      const result = await service.getOrderVolumeReport(ReportGroupBy.DAY);

      expect(result.data).toHaveLength(1);
      expect(result.data[0].food).toBe(5);
      expect(result.data[0].express).toBe(3);
      expect(result.data[0].ride).toBe(2);
      expect(result.data[0].total).toBe(10);
    });

    it('should return empty data when no orders exist', async () => {
      const result = await service.getOrderVolumeReport(ReportGroupBy.DAY);

      expect(result.data).toEqual([]);
    });
  });

  describe('getTopPerformers', () => {
    it('should return top drivers', async () => {
      const driverQb = {
        select: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        innerJoin: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        groupBy: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([
          { id: 'driver-1', metric: '50' },
          { id: 'driver-2', metric: '30' },
        ]),
      };
      rideRequestRepository.createQueryBuilder.mockReturnValue(driverQb);

      const userQb = {
        select: jest.fn().mockReturnThis(),
        innerJoin: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([
          { id: 'user-1', name: 'Driver One' },
          { id: 'user-2', name: 'Driver Two' },
        ]),
      };
      userRepository.createQueryBuilder.mockReturnValue(userQb);

      const result = await service.getTopPerformers('drivers', 10);

      expect(result.data).toHaveLength(2);
      expect(result.data[0].metric).toBe(50);
    });

    it('should return top merchants', async () => {
      const merchantQb = {
        select: jest.fn().mockReturnThis(),
        addSelect: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        groupBy: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([{ id: 'merchant-1', metric: '100' }]),
      };
      foodOrderRepository.createQueryBuilder.mockReturnValue(merchantQb);

      const managerQb = {
        select: jest.fn().mockReturnThis(),
        from: jest.fn().mockReturnThis(),
        where: jest.fn().mockReturnThis(),
        getRawMany: jest.fn().mockResolvedValue([{ id: 'merchant-1', name: 'Best Restaurant' }]),
      };
      foodOrderRepository.manager.createQueryBuilder.mockReturnValue(managerQb);

      const result = await service.getTopPerformers('merchants', 10);

      expect(result.data).toHaveLength(1);
      expect(result.data[0].name).toBe('Best Restaurant');
    });

    it('should return empty data for unknown type', async () => {
      const result = await service.getTopPerformers('unknown', 10);

      expect(result.data).toEqual([]);
    });
  });
});
