import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException } from '@nestjs/common';
import { NotificationService } from '../../modules/notification/notification.service';
import { Notification, NotificationType } from '../../database/entities/notification.entity';
import { User } from '../../database/entities/user.entity';

describe('NotificationService', () => {
  let service: NotificationService;
  let notificationRepository: {
    create: jest.Mock;
    save: jest.Mock;
    findOne: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let userRepository: { findOne: jest.Mock };

  const mockQueryBuilder = {
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    orderBy: jest.fn().mockReturnThis(),
    skip: jest.fn().mockReturnThis(),
    take: jest.fn().mockReturnThis(),
    getManyAndCount: jest.fn(),
    update: jest.fn().mockReturnThis(),
    set: jest.fn().mockReturnThis(),
    execute: jest.fn(),
  };

  beforeEach(async () => {
    notificationRepository = {
      create: jest.fn(),
      save: jest.fn(),
      findOne: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(mockQueryBuilder),
    };

    userRepository = {
      findOne: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        NotificationService,
        { provide: getRepositoryToken(Notification), useValue: notificationRepository },
        { provide: getRepositoryToken(User), useValue: userRepository },
      ],
    }).compile();

    service = module.get<NotificationService>(NotificationService);
  });

  describe('createNotification', () => {
    it('should create a notification', async () => {
      const dto = {
        type: NotificationType.ORDER_UPDATE,
        title: 'Order Updated',
        body: 'Your order has been updated',
      };
      const notification = { id: '1', userId: 'user1', ...dto, isRead: false };

      notificationRepository.create.mockReturnValue(notification);
      notificationRepository.save.mockResolvedValue(notification);

      const result = await service.createNotification('user1', dto);

      expect(result).toEqual(notification);
      expect(notificationRepository.create).toHaveBeenCalledWith({
        userId: 'user1',
        ...dto,
      });
    });
  });

  describe('getNotifications', () => {
    it('should return paginated notifications', async () => {
      const notifications = [{ id: '1', title: 'Test' }];
      mockQueryBuilder.getManyAndCount.mockResolvedValue([notifications, 1]);

      const result = await service.getNotifications('user1', { page: 1, limit: 20 });

      expect(result.data).toEqual(notifications);
      expect(result.total).toBe(1);
    });

    it('should filter by type', async () => {
      mockQueryBuilder.getManyAndCount.mockResolvedValue([[], 0]);

      await service.getNotifications('user1', {
        page: 1,
        limit: 20,
        type: NotificationType.PROMOTION,
      });

      expect(mockQueryBuilder.andWhere).toHaveBeenCalledWith(
        'notification.type = :type',
        { type: NotificationType.PROMOTION },
      );
    });
  });

  describe('markAsRead', () => {
    it('should mark notification as read', async () => {
      const notification = { id: '1', userId: 'user1', isRead: false };
      const readNotification = { ...notification, isRead: true, readAt: expect.any(Date) };

      notificationRepository.findOne.mockResolvedValue(notification);
      notificationRepository.save.mockResolvedValue(readNotification);

      const result = await service.markAsRead('1', 'user1');

      expect(result.isRead).toBe(true);
    });

    it('should throw NotFoundException when notification not found', async () => {
      notificationRepository.findOne.mockResolvedValue(null);

      await expect(service.markAsRead('1', 'user1')).rejects.toThrow(NotFoundException);
    });
  });

  describe('markAllAsRead', () => {
    it('should mark all notifications as read', async () => {
      mockQueryBuilder.execute.mockResolvedValue({ affected: 3 });

      await service.markAllAsRead('user1');

      expect(mockQueryBuilder.execute).toHaveBeenCalled();
    });
  });

  describe('getPreferences', () => {
    it('should return default preferences', async () => {
      userRepository.findOne.mockResolvedValue({ id: 'user1' });

      const result = await service.getPreferences('user1');

      expect(result.orderUpdates).toBe(true);
      expect(result.promotions).toBe(true);
    });

    it('should throw NotFoundException when user not found', async () => {
      userRepository.findOne.mockResolvedValue(null);

      await expect(service.getPreferences('user1')).rejects.toThrow(NotFoundException);
    });
  });

  describe('updatePreferences', () => {
    it('should update preferences', async () => {
      userRepository.findOne.mockResolvedValue({ id: 'user1' });

      const result = await service.updatePreferences('user1', { promotions: false });

      expect(result.promotions).toBe(false);
      expect(result.orderUpdates).toBe(true);
    });
  });
});
