import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User, UserRole } from '../../database/entities/user.entity';
import { Merchant } from '../../database/entities/merchant.entity';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { SupportTicket } from '../../database/entities/support-ticket.entity';
import { AuditLog } from '../../database/entities/audit-log.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { ExpressOrder } from '../../database/entities/express-order.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { RideRequest } from '../../database/entities/ride-request.entity';
import { ManageUserDto } from './dto/manage-user.dto';
import { ListUsersDto } from './dto/list-users.dto';
import { VerifyMerchantDto } from './dto/verify-merchant.dto';
import { VerifyDriverDto } from './dto/verify-driver.dto';

@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    @InjectRepository(Merchant)
    private readonly merchantRepository: Repository<Merchant>,
    @InjectRepository(Driver)
    private readonly driverRepository: Repository<Driver>,
    @InjectRepository(SupportTicket)
    private readonly supportTicketRepository: Repository<SupportTicket>,
    @InjectRepository(AuditLog)
    private readonly auditLogRepository: Repository<AuditLog>,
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

  async listUsers(query: ListUsersDto): Promise<{ data: User[]; total: number }> {
    const { role, isActive, search, page = 1, limit = 20 } = query;

    const qb = this.userRepository.createQueryBuilder('user');

    if (role) {
      qb.andWhere('user.role = :role', { role });
    }

    if (isActive !== undefined) {
      qb.andWhere('user.isActive = :isActive', { isActive });
    }

    if (search) {
      qb.andWhere(
        '(user.fullName ILIKE :search OR user.email ILIKE :search OR user.phone ILIKE :search)',
        { search: `%${search}%` },
      );
    }

    qb.orderBy('user.createdAt', 'DESC');

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  async editUser(id: string, dto: ManageUserDto): Promise<User> {
    const user = await this.userRepository.findOne({ where: { id } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    const updatedUser = { ...user, ...dto };
    return this.userRepository.save(updatedUser);
  }

  async suspendUser(id: string): Promise<User> {
    const user = await this.userRepository.findOne({ where: { id } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (!user.isActive) {
      throw new BadRequestException('User is already suspended');
    }

    const suspendedUser = { ...user, isActive: false };
    return this.userRepository.save(suspendedUser);
  }

  async listMerchants(
    query: ListUsersDto,
  ): Promise<{ data: Merchant[]; total: number }> {
    const { isActive, search, page = 1, limit = 20 } = query;

    const qb = this.merchantRepository.createQueryBuilder('merchant');

    if (isActive !== undefined) {
      qb.andWhere('merchant.isActive = :isActive', { isActive });
    }

    if (search) {
      qb.andWhere('merchant.name ILIKE :search', { search: `%${search}%` });
    }

    qb.orderBy('merchant.createdAt', 'DESC');

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  async verifyMerchant(id: string, dto: VerifyMerchantDto): Promise<Merchant> {
    const merchant = await this.merchantRepository.findOne({ where: { id } });
    if (!merchant) {
      throw new NotFoundException('Merchant not found');
    }

    if (dto.approved) {
      const verifiedMerchant = { ...merchant, isVerified: true, isActive: true };
      return this.merchantRepository.save(verifiedMerchant);
    }

    const rejectedMerchant = { ...merchant, isVerified: false, isActive: false };
    return this.merchantRepository.save(rejectedMerchant);
  }

  async listDrivers(
    query: ListUsersDto,
  ): Promise<{ data: Driver[]; total: number }> {
    const { isActive, search, page = 1, limit = 20 } = query;

    const qb = this.driverRepository
      .createQueryBuilder('driver')
      .leftJoinAndSelect('driver.user', 'user');

    if (isActive !== undefined) {
      qb.andWhere('user.isActive = :isActive', { isActive });
    }

    if (search) {
      qb.andWhere(
        '(user.fullName ILIKE :search OR user.phone ILIKE :search)',
        { search: `%${search}%` },
      );
    }

    qb.orderBy('driver.createdAt', 'DESC');

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  async verifyDriver(id: string, dto: VerifyDriverDto): Promise<Driver> {
    const driver = await this.driverRepository.findOne({ where: { id } });
    if (!driver) {
      throw new NotFoundException('Driver not found');
    }

    if (dto.approved) {
      const verifiedDriver = { ...driver, isVerified: true };
      return this.driverRepository.save(verifiedDriver);
    }

    const rejectedDriver = {
      ...driver,
      isVerified: false,
      status: DriverStatus.SUSPENDED,
    };
    return this.driverRepository.save(rejectedDriver);
  }

  async listSupportTickets(
    query: ListUsersDto,
  ): Promise<{ data: SupportTicket[]; total: number }> {
    const { page = 1, limit = 20, search } = query;

    const qb = this.supportTicketRepository
      .createQueryBuilder('ticket')
      .leftJoinAndSelect('ticket.user', 'user')
      .leftJoinAndSelect('ticket.assignedTo', 'assignedTo');

    if (search) {
      qb.andWhere('ticket.subject ILIKE :search', { search: `%${search}%` });
    }

    qb.orderBy('ticket.createdAt', 'DESC');

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  async updateSupportTicket(
    id: string,
    updates: Partial<SupportTicket>,
  ): Promise<SupportTicket> {
    const ticket = await this.supportTicketRepository.findOne({ where: { id } });
    if (!ticket) {
      throw new NotFoundException('Support ticket not found');
    }

    const updatedTicket = { ...ticket, ...updates };
    return this.supportTicketRepository.save(updatedTicket);
  }

  async listOrders(
    query: ListUsersDto,
  ): Promise<{
    data: Array<{
      id: string;
      type: string;
      customerId: string;
      status: string;
      total: number;
      createdAt: Date;
    }>;
    total: number;
  }> {
    const { page = 1, limit = 20 } = query;

    const [foodOrders, foodTotal] = await this.foodOrderRepository
      .createQueryBuilder('o')
      .orderBy('o.createdAt', 'DESC')
      .skip(0)
      .take(100)
      .getManyAndCount();

    const [expressOrders, expressTotal] = await this.expressOrderRepository
      .createQueryBuilder('o')
      .orderBy('o.createdAt', 'DESC')
      .skip(0)
      .take(100)
      .getManyAndCount();

    const [martOrders, martTotal] = await this.martOrderRepository
      .createQueryBuilder('o')
      .orderBy('o.createdAt', 'DESC')
      .skip(0)
      .take(100)
      .getManyAndCount();

    const [hotelBookings, hotelTotal] = await this.hotelBookingRepository
      .createQueryBuilder('b')
      .orderBy('b.createdAt', 'DESC')
      .skip(0)
      .take(100)
      .getManyAndCount();

    const [rideRequests, rideTotal] = await this.rideRequestRepository
      .createQueryBuilder('r')
      .orderBy('r.createdAt', 'DESC')
      .skip(0)
      .take(100)
      .getManyAndCount();

    const allOrders = [
      ...foodOrders.map((o) => ({
        id: o.id,
        type: 'food' as const,
        customerId: o.customerId,
        status: o.status,
        total: Number(o.total),
        createdAt: o.createdAt,
      })),
      ...expressOrders.map((o) => ({
        id: o.id,
        type: 'express' as const,
        customerId: o.customerId,
        status: o.status,
        total: Number(o.deliveryFee),
        createdAt: o.createdAt,
      })),
      ...martOrders.map((o) => ({
        id: o.id,
        type: 'mart' as const,
        customerId: o.customerId,
        status: o.status,
        total: Number(o.total),
        createdAt: o.createdAt,
      })),
      ...hotelBookings.map((b) => ({
        id: b.id,
        type: 'hotel' as const,
        customerId: b.customerId,
        status: b.status,
        total: Number(b.totalAmount),
        createdAt: b.createdAt,
      })),
      ...rideRequests.map((r) => ({
        id: r.id,
        type: 'ride' as const,
        customerId: r.customerId,
        status: r.status,
        total: Number(r.actualFare ?? r.estimatedFare ?? 0),
        createdAt: r.createdAt,
      })),
    ];

    allOrders.sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime());

    const total = foodTotal + expressTotal + martTotal + hotelTotal + rideTotal;
    const skip = (page - 1) * limit;
    const data = allOrders.slice(skip, skip + limit);

    return { data, total };
  }

  async listAuditLogs(
    query: ListUsersDto,
  ): Promise<{ data: AuditLog[]; total: number }> {
    const { page = 1, limit = 20 } = query;

    const qb = this.auditLogRepository
      .createQueryBuilder('log')
      .leftJoinAndSelect('log.admin', 'admin')
      .orderBy('log.createdAt', 'DESC');

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  async createAuditLog(
    adminId: string,
    action: string,
    targetType: string,
    targetId: string,
    details?: Record<string, unknown>,
    ipAddress?: string,
  ): Promise<AuditLog> {
    const log = this.auditLogRepository.create({
      adminId,
      action,
      targetType,
      targetId,
      details,
      ipAddress,
    });

    return this.auditLogRepository.save(log);
  }
}
