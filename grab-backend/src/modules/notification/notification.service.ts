import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Notification, NotificationType } from '../../database/entities/notification.entity';
import { User } from '../../database/entities/user.entity';
import { CreateNotificationDto, NotificationFiltersDto, NotificationPreferencesDto } from './dto';

const DEFAULT_PREFERENCES = {
  orderUpdates: true,
  rideUpdates: true,
  promotions: true,
  system: true,
  payments: true,
};

@Injectable()
export class NotificationService {
  constructor(
    @InjectRepository(Notification)
    private readonly notificationRepository: Repository<Notification>,
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
  ) {}

  async createNotification(
    userId: string,
    dto: CreateNotificationDto,
  ): Promise<Notification> {
    const notification = this.notificationRepository.create({
      userId,
      type: dto.type,
      title: dto.title,
      body: dto.body,
      data: dto.data,
    });

    return this.notificationRepository.save(notification);
  }

  async getNotifications(
    userId: string,
    filters: NotificationFiltersDto,
  ): Promise<{ data: Notification[]; total: number }> {
    const { page = 1, limit = 20, type, isRead } = filters;

    const queryBuilder = this.notificationRepository
      .createQueryBuilder('notification')
      .where('notification.userId = :userId', { userId });

    if (type) {
      queryBuilder.andWhere('notification.type = :type', { type });
    }

    if (isRead !== undefined) {
      queryBuilder.andWhere('notification.isRead = :isRead', { isRead });
    }

    queryBuilder
      .orderBy('notification.createdAt', 'DESC')
      .skip((page - 1) * limit)
      .take(limit);

    const [data, total] = await queryBuilder.getManyAndCount();

    return { data, total };
  }

  async markAsRead(notificationId: string, userId: string): Promise<Notification> {
    const notification = await this.notificationRepository.findOne({
      where: { id: notificationId, userId },
    });

    if (!notification) {
      throw new NotFoundException('Notification not found');
    }

    const updatedNotification = {
      ...notification,
      isRead: true,
      readAt: new Date(),
    };

    return this.notificationRepository.save(updatedNotification);
  }

  async markAllAsRead(userId: string): Promise<void> {
    await this.notificationRepository
      .createQueryBuilder()
      .update(Notification)
      .set({ isRead: true, readAt: new Date() })
      .where('userId = :userId', { userId })
      .andWhere('isRead = :isRead', { isRead: false })
      .execute();
  }

  async getPreferences(userId: string): Promise<Record<string, boolean>> {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    return DEFAULT_PREFERENCES;
  }

  async updatePreferences(
    userId: string,
    prefs: NotificationPreferencesDto,
  ): Promise<Record<string, boolean>> {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    return { ...DEFAULT_PREFERENCES, ...prefs };
  }
}
