import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { FoodOrder, FoodOrderStatus, PaymentStatus } from '../../database/entities/food-order.entity';
import { FoodOrderItem } from '../../database/entities/food-order-item.entity';
import { PlaceFoodOrderDto } from './dto/place-food-order.dto';
import { OrderHistoryQueryDto } from './dto/order-history-query.dto';

const VALID_STATUS_TRANSITIONS: Record<FoodOrderStatus, FoodOrderStatus[]> = {
  [FoodOrderStatus.PENDING]: [FoodOrderStatus.CONFIRMED, FoodOrderStatus.CANCELLED],
  [FoodOrderStatus.CONFIRMED]: [FoodOrderStatus.PREPARING, FoodOrderStatus.CANCELLED],
  [FoodOrderStatus.PREPARING]: [FoodOrderStatus.READY, FoodOrderStatus.CANCELLED],
  [FoodOrderStatus.READY]: [FoodOrderStatus.PICKED_UP, FoodOrderStatus.CANCELLED],
  [FoodOrderStatus.PICKED_UP]: [FoodOrderStatus.ON_THE_WAY],
  [FoodOrderStatus.ON_THE_WAY]: [FoodOrderStatus.DELIVERED],
  [FoodOrderStatus.DELIVERED]: [],
  [FoodOrderStatus.CANCELLED]: [],
};

@Injectable()
export class FoodOrderService {
  constructor(
    @InjectRepository(FoodOrder)
    private readonly orderRepository: Repository<FoodOrder>,
    @InjectRepository(FoodOrderItem)
    private readonly orderItemRepository: Repository<FoodOrderItem>,
  ) {}

  async placeOrder(customerId: string, dto: PlaceFoodOrderDto): Promise<FoodOrder> {
    if (!dto.items || dto.items.length === 0) {
      throw new BadRequestException('Order must contain at least one item');
    }

    const subtotal = dto.items.reduce(
      (sum, item) => sum + item.unitPrice * item.quantity,
      0,
    );
    const deliveryFee = this.calculateDeliveryFee(subtotal);
    const platformFee = this.calculatePlatformFee(subtotal);
    const discount = 0;
    const tip = dto.tip ?? 0;
    const total = subtotal + deliveryFee + platformFee - discount + tip;

    const order = this.orderRepository.create({
      customerId,
      merchantId: dto.merchantId,
      status: FoodOrderStatus.PENDING,
      deliveryAddress: dto.deliveryAddress,
      deliveryLocation: dto.deliveryLocation,
      subtotal,
      deliveryFee,
      platformFee,
      discount,
      tip,
      total,
      paymentMethod: dto.paymentMethod,
      paymentStatus: PaymentStatus.PENDING,
      promoCode: dto.promoCode,
      specialInstructions: dto.specialInstructions,
      isGroupOrder: dto.isGroupOrder ?? false,
      scheduledAt: dto.scheduledAt ? new Date(dto.scheduledAt) : undefined,
    });

    const savedOrder = await this.orderRepository.save(order);

    const items = dto.items.map((item) =>
      this.orderItemRepository.create({
        orderId: savedOrder.id,
        menuItemId: item.menuItemId,
        name: item.name,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        variantSelections: item.variantSelections,
        specialInstructions: item.specialInstructions,
        subtotal: item.unitPrice * item.quantity,
      }),
    );

    await this.orderItemRepository.save(items);

    return savedOrder;
  }

  async getOrder(orderId: string): Promise<FoodOrder & { items: FoodOrderItem[] }> {
    const order = await this.orderRepository.findOne({
      where: { id: orderId },
    });

    if (!order) {
      throw new NotFoundException('Order not found');
    }

    const items = await this.orderItemRepository.find({
      where: { orderId },
    });

    return { ...order, items };
  }

  async confirmOrder(orderId: string, merchantId: string): Promise<FoodOrder> {
    const order = await this.findOrderById(orderId);

    if (order.merchantId !== merchantId) {
      throw new BadRequestException('Order does not belong to this merchant');
    }

    this.validateStatusTransition(order.status, FoodOrderStatus.CONFIRMED);

    const updated = {
      ...order,
      status: FoodOrderStatus.CONFIRMED,
      confirmedAt: new Date(),
    };

    return this.orderRepository.save(updated);
  }

  async markReady(orderId: string, merchantId: string): Promise<FoodOrder> {
    const order = await this.findOrderById(orderId);

    if (order.merchantId !== merchantId) {
      throw new BadRequestException('Order does not belong to this merchant');
    }

    this.validateStatusTransition(order.status, FoodOrderStatus.READY);

    const updated = {
      ...order,
      status: FoodOrderStatus.READY,
      readyAt: new Date(),
    };

    return this.orderRepository.save(updated);
  }

  async pickupOrder(orderId: string, deliveryPartnerId: string): Promise<FoodOrder> {
    const order = await this.findOrderById(orderId);

    this.validateStatusTransition(order.status, FoodOrderStatus.PICKED_UP);

    const updated = {
      ...order,
      deliveryPartnerId,
      status: FoodOrderStatus.PICKED_UP,
      pickedUpAt: new Date(),
    };

    return this.orderRepository.save(updated);
  }

  async deliverOrder(orderId: string, deliveryPartnerId: string, photoUrl?: string): Promise<FoodOrder> {
    const order = await this.findOrderById(orderId);

    if (order.deliveryPartnerId !== deliveryPartnerId) {
      throw new BadRequestException('Order is not assigned to this delivery partner');
    }

    this.validateStatusTransition(order.status, FoodOrderStatus.DELIVERED);

    const updated = {
      ...order,
      status: FoodOrderStatus.DELIVERED,
      deliveredAt: new Date(),
      photoProofUrl: photoUrl,
      paymentStatus: PaymentStatus.PAID,
    };

    return this.orderRepository.save(updated);
  }

  async cancelOrder(orderId: string, userId: string, reason: string): Promise<FoodOrder> {
    const order = await this.findOrderById(orderId);

    if (order.customerId !== userId && order.merchantId !== userId) {
      throw new BadRequestException('Only the customer or merchant can cancel the order');
    }

    if (!reason || reason.trim().length === 0) {
      throw new BadRequestException('Cancellation reason is required');
    }

    this.validateStatusTransition(order.status, FoodOrderStatus.CANCELLED);

    const updated = {
      ...order,
      status: FoodOrderStatus.CANCELLED,
      cancelledAt: new Date(),
      specialInstructions: order.specialInstructions
        ? `${order.specialInstructions}\nCancelled: ${reason}`
        : `Cancelled: ${reason}`,
    };

    return this.orderRepository.save(updated);
  }

  async getHistory(
    userId: string,
    filters: OrderHistoryQueryDto,
  ): Promise<{ data: FoodOrder[]; total: number }> {
    const { status, page = 1, limit = 20 } = filters;

    const qb = this.orderRepository
      .createQueryBuilder('order')
      .where('order.customerId = :userId', { userId });

    if (status) {
      qb.andWhere('order.status = :status', { status });
    }

    qb.orderBy('order.createdAt', 'DESC');

    const skip = (page - 1) * limit;
    qb.skip(skip).take(limit);

    const [data, total] = await qb.getManyAndCount();
    return { data, total };
  }

  private async findOrderById(orderId: string): Promise<FoodOrder> {
    const order = await this.orderRepository.findOne({
      where: { id: orderId },
    });

    if (!order) {
      throw new NotFoundException('Order not found');
    }

    return order;
  }

  private validateStatusTransition(current: FoodOrderStatus, next: FoodOrderStatus): void {
    const allowed = VALID_STATUS_TRANSITIONS[current];
    if (!allowed.includes(next)) {
      throw new BadRequestException(
        `Cannot transition from '${current}' to '${next}'`,
      );
    }
  }

  private calculateDeliveryFee(subtotal: number): number {
    if (subtotal >= 30) return 0;
    return 2.99;
  }

  private calculatePlatformFee(subtotal: number): number {
    return Number((subtotal * 0.05).toFixed(2));
  }
}
