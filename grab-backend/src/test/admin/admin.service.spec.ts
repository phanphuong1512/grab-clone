import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, BadRequestException } from '@nestjs/common';
import { AdminService } from '../../modules/admin/admin.service';
import { User, UserRole } from '../../database/entities/user.entity';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { SupportTicket } from '../../database/entities/support-ticket.entity';
import { AuditLog } from '../../database/entities/audit-log.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { ExpressOrder } from '../../database/entities/express-order.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { RideRequest } from '../../database/entities/ride-request.entity';

describe('AdminService', () => {
  let service: AdminService;
  let userRepository: {
    findOne: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let merchantRepository: {
    findOne: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let driverRepository: {
    findOne: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let supportTicketRepository: {
    findOne: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let auditLogRepository: {
    create: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };

  const mockQb = {
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    leftJoinAndSelect: jest.fn().mockReturnThis(),
    orderBy: jest.fn().mockReturnThis(),
    skip: jest.fn().mockReturnThis(),
    take: jest.fn().mockReturnThis(),
    getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
    getMany: jest.fn().mockResolvedValue([]),
  };

  const mockUser: Partial<User> = {
    id: 'user-1',
    fullName: 'Test User',
    email: 'test@example.com',
    role: UserRole.CUSTOMER,
    isActive: true,
    isVerified: true,
  };

  const mockMerchant: Partial<Merchant> = {
    id: 'merchant-1',
    name: 'Test Merchant',
    merchantType: MerchantType.RESTAURANT,
    isVerified: false,
    isActive: true,
  };

  const mockDriver: Partial<Driver> = {
    id: 'driver-1',
    userId: 'user-driver-1',
    driverType: 'ride' as any,
    status: DriverStatus.OFFLINE,
    isVerified: false,
  };

  beforeEach(async () => {
    const createQb = () => ({ ...mockQb });

    userRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(createQb()),
    };

    merchantRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(createQb()),
    };

    driverRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(createQb()),
    };

    supportTicketRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(createQb()),
    };

    auditLogRepository = {
      create: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(createQb()),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AdminService,
        { provide: getRepositoryToken(User), useValue: userRepository },
        { provide: getRepositoryToken(Merchant), useValue: merchantRepository },
        { provide: getRepositoryToken(Driver), useValue: driverRepository },
        { provide: getRepositoryToken(SupportTicket), useValue: supportTicketRepository },
        { provide: getRepositoryToken(AuditLog), useValue: auditLogRepository },
        { provide: getRepositoryToken(FoodOrder), useValue: {} },
        { provide: getRepositoryToken(ExpressOrder), useValue: {} },
        { provide: getRepositoryToken(MartOrder), useValue: {} },
        { provide: getRepositoryToken(HotelBooking), useValue: {} },
        { provide: getRepositoryToken(RideRequest), useValue: {} },
      ],
    }).compile();

    service = module.get<AdminService>(AdminService);
  });

  describe('listUsers', () => {
    it('should return paginated users', async () => {
      const qb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[mockUser], 1]),
      };
      userRepository.createQueryBuilder.mockReturnValue(qb);

      const result = await service.listUsers({ page: 1, limit: 20 });

      expect(result.data).toEqual([mockUser]);
      expect(result.total).toBe(1);
      expect(qb.orderBy).toHaveBeenCalledWith('user.createdAt', 'DESC');
    });

    it('should apply role filter', async () => {
      const qb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      };
      userRepository.createQueryBuilder.mockReturnValue(qb);

      await service.listUsers({ role: UserRole.ADMIN, page: 1, limit: 20 });

      expect(qb.andWhere).toHaveBeenCalledWith('user.role = :role', { role: UserRole.ADMIN });
    });

    it('should apply search filter', async () => {
      const qb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      };
      userRepository.createQueryBuilder.mockReturnValue(qb);

      await service.listUsers({ search: 'Test', page: 1, limit: 20 });

      expect(qb.andWhere).toHaveBeenCalledWith(
        expect.stringContaining('ILIKE'),
        { search: '%Test%' },
      );
    });
  });

  describe('editUser', () => {
    it('should update user details', async () => {
      userRepository.findOne.mockResolvedValue(mockUser);
      userRepository.save.mockResolvedValue({ ...mockUser, fullName: 'Updated Name' });

      const result = await service.editUser('user-1', { fullName: 'Updated Name' });

      expect(result.fullName).toBe('Updated Name');
      expect(userRepository.save).toHaveBeenCalled();
    });

    it('should throw NotFoundException for non-existent user', async () => {
      userRepository.findOne.mockResolvedValue(null);

      await expect(
        service.editUser('nonexistent', { fullName: 'Test' }),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('suspendUser', () => {
    it('should suspend an active user', async () => {
      userRepository.findOne.mockResolvedValue(mockUser);
      userRepository.save.mockResolvedValue({ ...mockUser, isActive: false });

      const result = await service.suspendUser('user-1');

      expect(result.isActive).toBe(false);
    });

    it('should throw NotFoundException for non-existent user', async () => {
      userRepository.findOne.mockResolvedValue(null);

      await expect(service.suspendUser('nonexistent')).rejects.toThrow(NotFoundException);
    });

    it('should throw BadRequestException for already suspended user', async () => {
      userRepository.findOne.mockResolvedValue({ ...mockUser, isActive: false });

      await expect(service.suspendUser('user-1')).rejects.toThrow(BadRequestException);
    });
  });

  describe('listMerchants', () => {
    it('should return paginated merchants', async () => {
      const qb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[mockMerchant], 1]),
      };
      merchantRepository.createQueryBuilder.mockReturnValue(qb);

      const result = await service.listMerchants({ page: 1, limit: 20 });

      expect(result.data).toEqual([mockMerchant]);
      expect(result.total).toBe(1);
    });
  });

  describe('verifyMerchant', () => {
    it('should approve a merchant', async () => {
      merchantRepository.findOne.mockResolvedValue(mockMerchant);
      merchantRepository.save.mockResolvedValue({ ...mockMerchant, isVerified: true, isActive: true });

      const result = await service.verifyMerchant('merchant-1', { approved: true });

      expect(result.isVerified).toBe(true);
      expect(result.isActive).toBe(true);
    });

    it('should reject a merchant', async () => {
      merchantRepository.findOne.mockResolvedValue(mockMerchant);
      merchantRepository.save.mockResolvedValue({ ...mockMerchant, isVerified: false, isActive: false });

      const result = await service.verifyMerchant('merchant-1', { approved: false });

      expect(result.isVerified).toBe(false);
      expect(result.isActive).toBe(false);
    });

    it('should throw NotFoundException for non-existent merchant', async () => {
      merchantRepository.findOne.mockResolvedValue(null);

      await expect(
        service.verifyMerchant('nonexistent', { approved: true }),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('listDrivers', () => {
    it('should return paginated drivers with user join', async () => {
      const qb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        leftJoinAndSelect: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[mockDriver], 1]),
      };
      driverRepository.createQueryBuilder.mockReturnValue(qb);

      const result = await service.listDrivers({ page: 1, limit: 20 });

      expect(result.data).toEqual([mockDriver]);
      expect(result.total).toBe(1);
      expect(qb.leftJoinAndSelect).toHaveBeenCalledWith('driver.user', 'user');
    });
  });

  describe('verifyDriver', () => {
    it('should approve a driver', async () => {
      driverRepository.findOne.mockResolvedValue(mockDriver);
      driverRepository.save.mockResolvedValue({ ...mockDriver, isVerified: true });

      const result = await service.verifyDriver('driver-1', { approved: true });

      expect(result.isVerified).toBe(true);
    });

    it('should reject a driver and set status to suspended', async () => {
      driverRepository.findOne.mockResolvedValue(mockDriver);
      driverRepository.save.mockResolvedValue({
        ...mockDriver,
        isVerified: false,
        status: DriverStatus.SUSPENDED,
      });

      const result = await service.verifyDriver('driver-1', { approved: false });

      expect(result.isVerified).toBe(false);
      expect(result.status).toBe(DriverStatus.SUSPENDED);
    });

    it('should throw NotFoundException for non-existent driver', async () => {
      driverRepository.findOne.mockResolvedValue(null);

      await expect(
        service.verifyDriver('nonexistent', { approved: true }),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('listSupportTickets', () => {
    it('should return paginated tickets with joins', async () => {
      const qb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        leftJoinAndSelect: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      };
      supportTicketRepository.createQueryBuilder.mockReturnValue(qb);

      await service.listSupportTickets({ page: 1, limit: 20 });

      expect(qb.leftJoinAndSelect).toHaveBeenCalledWith('ticket.user', 'user');
      expect(qb.leftJoinAndSelect).toHaveBeenCalledWith('ticket.assignedTo', 'assignedTo');
    });
  });

  describe('updateSupportTicket', () => {
    it('should update an existing ticket', async () => {
      const ticket = { id: 'ticket-1', subject: 'Help', status: 'open' };
      supportTicketRepository.findOne.mockResolvedValue(ticket);
      supportTicketRepository.save.mockResolvedValue({ ...ticket, status: 'in_progress' });

      const result = await service.updateSupportTicket('ticket-1', { status: 'in_progress' } as any);

      expect(result.status).toBe('in_progress');
    });

    it('should throw NotFoundException for non-existent ticket', async () => {
      supportTicketRepository.findOne.mockResolvedValue(null);

      await expect(
        service.updateSupportTicket('nonexistent', {}),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('createAuditLog', () => {
    it('should create an audit log entry', async () => {
      const log = {
        id: 'log-1',
        adminId: 'admin-1',
        action: 'edit_user',
        targetType: 'user',
        targetId: 'user-1',
      };
      auditLogRepository.create.mockReturnValue(log);
      auditLogRepository.save.mockResolvedValue(log);

      const result = await service.createAuditLog('admin-1', 'edit_user', 'user', 'user-1');

      expect(result).toEqual(log);
      expect(auditLogRepository.create).toHaveBeenCalledWith({
        adminId: 'admin-1',
        action: 'edit_user',
        targetType: 'user',
        targetId: 'user-1',
        details: undefined,
        ipAddress: undefined,
      });
    });
  });
});
