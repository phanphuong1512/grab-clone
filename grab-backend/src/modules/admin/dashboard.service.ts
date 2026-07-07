import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../../database/entities/user.entity';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { FoodOrder, FoodOrderStatus } from '../../database/entities/food-order.entity';
import { ExpressOrder, ExpressOrderStatus } from '../../database/entities/express-order.entity';
import { MartOrder, MartOrderStatus } from '../../database/entities/mart-order.entity';
import { HotelBooking, BookingStatus } from '../../database/entities/hotel-booking.entity';
import { RideRequest, RideRequestStatus } from '../../database/entities/ride-request.entity';
import { DashboardMetricsDto, ServiceBreakdownDto } from './dto/dashboard-metrics.dto';

@Injectable()
export class DashboardService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    @InjectRepository(Driver)
    private readonly driverRepository: Repository<Driver>,
    @InjectRepository(FoodOrder)
    private readonly foodOrderRepository: Repository<FoodOrder>,
    @InjectRepository(ExpressOrder)
    private readonly expressOrderRepository: Repository<ExpressOrder>,
    @InjectRepository(MartOrder)
    private readonly martOrderRepository: Repository<MartOrder>,
    @InjectRepository(HotelBooking)
    private readonly hotelBookingRepository: Repository<HotelBooking>,
    @InjectRepository(RideRequest)
    private readonly rideRequestRepository: Repository<RideRequest>,
  ) {}

  async getDashboard(): Promise<DashboardMetricsDto> {
    const todayStart = new Date();
    todayStart.setHours(0, 0, 0, 0);

    const [activeUsers, onlineDrivers, activeOrders, todayRevenue, serviceBreakdown] =
      await Promise.all([
        this.countActiveUsers(),
        this.countOnlineDrivers(),
        this.countActiveOrders(),
        this.calculateTodayRevenue(todayStart),
        this.getServiceBreakdown(todayStart),
      ]);

    return {
      activeUsers,
      onlineDrivers,
      activeOrders,
      todayRevenue,
      serviceBreakdown,
    };
  }

  private async countActiveUsers(): Promise<number> {
    return this.userRepository.count({ where: { isActive: true } });
  }

  private async countOnlineDrivers(): Promise<number> {
    return this.driverRepository.count({
      where: { status: DriverStatus.ONLINE },
    });
  }

  private async countActiveOrders(): Promise<number> {
    const nonTerminalFoodStatuses = [
      FoodOrderStatus.PENDING,
      FoodOrderStatus.CONFIRMED,
      FoodOrderStatus.PREPARING,
      FoodOrderStatus.READY,
      FoodOrderStatus.PICKED_UP,
      FoodOrderStatus.ON_THE_WAY,
    ];

    const nonTerminalExpressStatuses = [
      ExpressOrderStatus.REQUESTED,
      ExpressOrderStatus.ASSIGNED,
      ExpressOrderStatus.PICKED_UP,
      ExpressOrderStatus.IN_TRANSIT,
    ];

    const nonTerminalMartStatuses = [
      MartOrderStatus.PENDING,
      MartOrderStatus.CONFIRMED,
      MartOrderStatus.PICKING,
      MartOrderStatus.READY,
      MartOrderStatus.OUT_FOR_DELIVERY,
    ];

    const nonTerminalRideStatuses = [
      RideRequestStatus.PENDING,
      RideRequestStatus.MATCHED,
      RideRequestStatus.ARRIVED,
      RideRequestStatus.IN_PROGRESS,
    ];

    const [foodActive, expressActive, martActive, hotelActive, rideActive] = await Promise.all([
      this.foodOrderRepository
        .createQueryBuilder('o')
        .where('o.status IN (:...statuses)', { statuses: nonTerminalFoodStatuses })
        .getCount(),
      this.expressOrderRepository
        .createQueryBuilder('o')
        .where('o.status IN (:...statuses)', { statuses: nonTerminalExpressStatuses })
        .getCount(),
      this.martOrderRepository
        .createQueryBuilder('o')
        .where('o.status IN (:...statuses)', { statuses: nonTerminalMartStatuses })
        .getCount(),
      this.hotelBookingRepository
        .createQueryBuilder('b')
        .where('b.status IN (:...statuses)', {
          statuses: [BookingStatus.PENDING, BookingStatus.CONFIRMED, BookingStatus.CHECKED_IN],
        })
        .getCount(),
      this.rideRequestRepository
        .createQueryBuilder('r')
        .where('r.status IN (:...statuses)', { statuses: nonTerminalRideStatuses })
        .getCount(),
    ]);

    return foodActive + expressActive + martActive + hotelActive + rideActive;
  }

  private async calculateTodayRevenue(todayStart: Date): Promise<number> {
    const sumOrNull = (value: number | null): number => Number(value ?? 0);

    const [foodRevenue, expressRevenue, martRevenue, hotelRevenue, rideRevenue] =
      await Promise.all([
        this.foodOrderRepository
          .createQueryBuilder('o')
          .select('SUM(o.total)', 'sum')
          .where('o.createdAt >= :today', { today: todayStart })
          .andWhere('o.paymentStatus = :status', { status: 'paid' })
          .getRawOne()
          .then((r) => sumOrNull(r?.sum)),
        this.expressOrderRepository
          .createQueryBuilder('o')
          .select('SUM(o.deliveryFee)', 'sum')
          .where('o.createdAt >= :today', { today: todayStart })
          .andWhere('o.paymentStatus = :status', { status: 'paid' })
          .getRawOne()
          .then((r) => sumOrNull(r?.sum)),
        this.martOrderRepository
          .createQueryBuilder('o')
          .select('SUM(o.total)', 'sum')
          .where('o.createdAt >= :today', { today: todayStart })
          .andWhere('o.paymentStatus = :status', { status: 'paid' })
          .getRawOne()
          .then((r) => sumOrNull(r?.sum)),
        this.hotelBookingRepository
          .createQueryBuilder('b')
          .select('SUM(b.totalAmount)', 'sum')
          .where('b.createdAt >= :today', { today: todayStart })
          .andWhere('b.paymentStatus = :status', { status: 'paid' })
          .getRawOne()
          .then((r) => sumOrNull(r?.sum)),
        this.rideRequestRepository
          .createQueryBuilder('r')
          .select('SUM(r.actualFare)', 'sum')
          .where('r.createdAt >= :today', { today: todayStart })
          .andWhere('r.status = :status', { status: RideRequestStatus.COMPLETED })
          .getRawOne()
          .then((r) => sumOrNull(r?.sum)),
      ]);

    return foodRevenue + expressRevenue + martRevenue + hotelRevenue + rideRevenue;
  }

  private async getServiceBreakdown(todayStart: Date): Promise<ServiceBreakdownDto> {
    const [food, express, mart, hotel, ride] = await Promise.all([
      this.foodOrderRepository
        .createQueryBuilder('o')
        .where('o.createdAt >= :today', { today: todayStart })
        .getCount(),
      this.expressOrderRepository
        .createQueryBuilder('o')
        .where('o.createdAt >= :today', { today: todayStart })
        .getCount(),
      this.martOrderRepository
        .createQueryBuilder('o')
        .where('o.createdAt >= :today', { today: todayStart })
        .getCount(),
      this.hotelBookingRepository
        .createQueryBuilder('b')
        .where('b.createdAt >= :today', { today: todayStart })
        .getCount(),
      this.rideRequestRepository
        .createQueryBuilder('r')
        .where('r.createdAt >= :today', { today: todayStart })
        .getCount(),
    ]);

    return { food, express, mart, hotel, ride };
  }
}
