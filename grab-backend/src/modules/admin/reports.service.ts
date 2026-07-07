import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../../database/entities/user.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { ExpressOrder } from '../../database/entities/express-order.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { RideRequest, RideRequestStatus } from '../../database/entities/ride-request.entity';
import { ReportGroupBy } from './dto/report-query.dto';

interface DateRange {
  start: Date;
  end: Date;
}

@Injectable()
export class ReportsService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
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

  async getRevenueReport(
    groupBy: ReportGroupBy,
    startDate?: string,
    endDate?: string,
  ): Promise<{ data: Array<{ date: string; revenue: number }>; total: number }> {
    const range = this.resolveDateRange(startDate, endDate);
    const truncExpr = this.getTruncExpression(groupBy);

    const [foodRevenue, expressRevenue, martRevenue, hotelRevenue, rideRevenue] =
      await Promise.all([
        this.sumByDateRange(this.foodOrderRepository, 'total', truncExpr, range),
        this.sumByDateRange(this.expressOrderRepository, 'deliveryFee', truncExpr, range),
        this.sumByDateRange(this.martOrderRepository, 'total', truncExpr, range),
        this.sumByDateRange(this.hotelBookingRepository, 'totalAmount', truncExpr, range),
        this.sumByDateRange(this.rideRequestRepository, 'actualFare', truncExpr, range, true),
      ]);

    const merged = this.mergeDateSeries(
      [foodRevenue, expressRevenue, martRevenue, hotelRevenue, rideRevenue],
      groupBy,
    );

    const total = merged.reduce((sum, row) => sum + row.revenue, 0);
    return { data: merged, total };
  }

  async getUserGrowthReport(
    groupBy: ReportGroupBy,
    startDate?: string,
    endDate?: string,
  ): Promise<{ data: Array<{ date: string; newUsers: number; totalUsers: number }> }> {
    const range = this.resolveDateRange(startDate, endDate);
    const truncExpr = this.getTruncExpression(groupBy);

    const rawData = await this.userRepository
      .createQueryBuilder('u')
      .select(`${truncExpr}`, 'date')
      .addSelect('COUNT(*)', 'newUsers')
      .where('u.createdAt >= :start', { start: range.start })
      .andWhere('u.createdAt <= :end', { end: range.end })
      .groupBy('date')
      .orderBy('date', 'ASC')
      .getRawMany();

    let totalUsers = await this.userRepository
      .createQueryBuilder('u')
      .where('u.createdAt < :start', { start: range.start })
      .getCount();

    const data = rawData.map((row) => {
      const newUsers = Number(row.newUsers);
      totalUsers += newUsers;
      return {
        date: row.date,
        newUsers,
        totalUsers,
      };
    });

    return { data };
  }

  async getOrderVolumeReport(
    groupBy: ReportGroupBy,
    startDate?: string,
    endDate?: string,
  ): Promise<{
    data: Array<{
      date: string;
      food: number;
      express: number;
      mart: number;
      hotel: number;
      ride: number;
      total: number;
    }>;
  }> {
    const range = this.resolveDateRange(startDate, endDate);
    const truncExpr = this.getTruncExpression(groupBy);

    const [food, express, mart, hotel, ride] = await Promise.all([
      this.countByDateRange(this.foodOrderRepository, truncExpr, range),
      this.countByDateRange(this.expressOrderRepository, truncExpr, range),
      this.countByDateRange(this.martOrderRepository, truncExpr, range),
      this.countByDateRange(this.hotelBookingRepository, truncExpr, range),
      this.countByDateRange(this.rideRequestRepository, truncExpr, range),
    ]);

    const dateMap = new Map<string, { food: number; express: number; mart: number; hotel: number; ride: number }>();

    const addToMap = (
      rows: Array<{ date: string; count: string }>,
      key: 'food' | 'express' | 'mart' | 'hotel' | 'ride',
    ) => {
      for (const row of rows) {
        const existing = dateMap.get(row.date) ?? { food: 0, express: 0, mart: 0, hotel: 0, ride: 0 };
        existing[key] = Number(row.count);
        dateMap.set(row.date, existing);
      }
    };

    addToMap(food, 'food');
    addToMap(express, 'express');
    addToMap(mart, 'mart');
    addToMap(hotel, 'hotel');
    addToMap(ride, 'ride');

    const data = Array.from(dateMap.entries())
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([date, counts]) => ({
        date,
        ...counts,
        total: counts.food + counts.express + counts.mart + counts.hotel + counts.ride,
      }));

    return { data };
  }

  async getTopPerformers(
    type: string,
    limit: number = 10,
  ): Promise<{ data: Array<{ id: string; name: string; metric: number }> }> {
    switch (type) {
      case 'drivers': {
        const drivers = await this.rideRequestRepository
          .createQueryBuilder('r')
          .select('r.driverId', 'id')
          .addSelect('COUNT(*)', 'metric')
          .where('r.status = :status', { status: RideRequestStatus.COMPLETED })
          .groupBy('r.driverId')
          .orderBy('metric', 'DESC')
          .limit(limit)
          .getRawMany();

        const data = await this.enrichDriverNames(drivers);
        return { data };
      }

      case 'merchants': {
        const merchants = await this.foodOrderRepository
          .createQueryBuilder('o')
          .select('o.merchantId', 'id')
          .addSelect('COUNT(*)', 'metric')
          .groupBy('o.merchantId')
          .orderBy('metric', 'DESC')
          .limit(limit)
          .getRawMany();

        const data = await this.enrichMerchantNames(merchants);
        return { data };
      }

      case 'customers': {
        const customers = await this.foodOrderRepository
          .createQueryBuilder('o')
          .select('o.customerId', 'id')
          .addSelect('SUM(o.total)', 'metric')
          .groupBy('o.customerId')
          .orderBy('metric', 'DESC')
          .limit(limit)
          .getRawMany();

        const data = await this.enrichUserNames(customers);
        return { data };
      }

      default:
        return { data: [] };
    }
  }

  private resolveDateRange(startDate?: string, endDate?: string): DateRange {
    const end = endDate ? new Date(endDate) : new Date();
    const start = startDate
      ? new Date(startDate)
      : new Date(end.getTime() - 30 * 24 * 60 * 60 * 1000);
    return { start, end };
  }

  private getTruncExpression(groupBy: ReportGroupBy): string {
    switch (groupBy) {
      case ReportGroupBy.WEEK:
        return "DATE_TRUNC('week', entity.createdAt)";
      case ReportGroupBy.MONTH:
        return "DATE_TRUNC('month', entity.createdAt)";
      case ReportGroupBy.DAY:
      default:
        return "DATE_TRUNC('day', entity.createdAt)";
    }
  }

  private async sumByDateRange(
    repository: Repository<any>,
    sumColumn: string,
    truncExpr: string,
    range: DateRange,
    onlyCompleted = false,
  ): Promise<Array<{ date: string; revenue: number }>> {
    const qb = repository
      .createQueryBuilder('entity')
      .select(truncExpr, 'date')
      .addSelect(`SUM(entity.${sumColumn})`, 'revenue')
      .where('entity.createdAt >= :start', { start: range.start })
      .andWhere('entity.createdAt <= :end', { end: range.end });

    if (onlyCompleted) {
      qb.andWhere('entity.status = :status', { status: RideRequestStatus.COMPLETED });
    }

    qb.groupBy('date').orderBy('date', 'ASC');

    const raw = await qb.getRawMany();
    return raw.map((row) => ({
      date: row.date,
      revenue: Number(row.revenue ?? 0),
    }));
  }

  private async countByDateRange(
    repository: Repository<any>,
    truncExpr: string,
    range: DateRange,
  ): Promise<Array<{ date: string; count: string }>> {
    return repository
      .createQueryBuilder('entity')
      .select(truncExpr, 'date')
      .addSelect('COUNT(*)', 'count')
      .where('entity.createdAt >= :start', { start: range.start })
      .andWhere('entity.createdAt <= :end', { end: range.end })
      .groupBy('date')
      .orderBy('date', 'ASC')
      .getRawMany();
  }

  private mergeDateSeries(
    series: Array<Array<{ date: string; revenue: number }>>,
    groupBy: ReportGroupBy,
  ): Array<{ date: string; revenue: number }> {
    const dateMap = new Map<string, number>();

    for (const rows of series) {
      for (const row of rows) {
        const key = this.normalizeDate(row.date, groupBy);
        dateMap.set(key, (dateMap.get(key) ?? 0) + row.revenue);
      }
    }

    return Array.from(dateMap.entries())
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([date, revenue]) => ({ date, revenue }));
  }

  private normalizeDate(dateStr: string, groupBy: ReportGroupBy): string {
    const d = new Date(dateStr);
    switch (groupBy) {
      case ReportGroupBy.MONTH:
        return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
      case ReportGroupBy.WEEK:
      case ReportGroupBy.DAY:
      default:
        return d.toISOString().split('T')[0];
    }
  }

  private async enrichDriverNames(
    rows: Array<{ id: string; metric: string }>,
  ): Promise<Array<{ id: string; name: string; metric: number }>> {
    if (rows.length === 0) return [];

    const ids = rows.map((r) => r.id);
    const drivers = await this.userRepository
      .createQueryBuilder('u')
      .innerJoin('drivers', 'd', 'd.userId = u.id')
      .select(['u.id AS id', 'u.fullName AS name'])
      .where('d.id IN (:...ids)', { ids })
      .getRawMany();

    const nameMap = new Map(drivers.map((d) => [d.id, d.name]));

    return rows.map((r) => ({
      id: r.id,
      name: nameMap.get(r.id) ?? 'Unknown',
      metric: Number(r.metric),
    }));
  }

  private async enrichMerchantNames(
    rows: Array<{ id: string; metric: string }>,
  ): Promise<Array<{ id: string; name: string; metric: number }>> {
    if (rows.length === 0) return [];

    const ids = rows.map((r) => r.id);
    const merchants = await this.foodOrderRepository.manager
      .createQueryBuilder()
      .select(['m.id AS id', 'm.name AS name'])
      .from('merchants', 'm')
      .where('m.id IN (:...ids)', { ids })
      .getRawMany();

    const nameMap = new Map(merchants.map((m) => [m.id, m.name]));

    return rows.map((r) => ({
      id: r.id,
      name: nameMap.get(r.id) ?? 'Unknown',
      metric: Number(r.metric),
    }));
  }

  private async enrichUserNames(
    rows: Array<{ id: string; metric: string }>,
  ): Promise<Array<{ id: string; name: string; metric: number }>> {
    if (rows.length === 0) return [];

    const ids = rows.map((r) => r.id);
    const users = await this.userRepository
      .createQueryBuilder('u')
      .select(['u.id AS id', 'u.fullName AS name'])
      .where('u.id IN (:...ids)', { ids })
      .getRawMany();

    const nameMap = new Map(users.map((u) => [u.id, u.name]));

    return rows.map((r) => ({
      id: r.id,
      name: nameMap.get(r.id) ?? 'Unknown',
      metric: Number(r.metric),
    }));
  }
}
