import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, DataSource } from 'typeorm';
import { MartOrder, MartOrderStatus } from '../../database/entities/mart-order.entity';
import { MartOrderItem } from '../../database/entities/mart-order-item.entity';
import { Product } from '../../database/entities/product.entity';
import { PlaceMartOrderDto } from './dto/place-mart-order.dto';

@Injectable()
export class MartOrderService {
  constructor(
    @InjectRepository(MartOrder)
    private readonly orderRepo: Repository<MartOrder>,
    @InjectRepository(MartOrderItem)
    private readonly itemRepo: Repository<MartOrderItem>,
    @InjectRepository(Product)
    private readonly productRepo: Repository<Product>,
    private readonly dataSource: DataSource,
  ) {}

  async placeOrder(customerId: string, dto: PlaceMartOrderDto): Promise<MartOrder> {
    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      let subtotal = 0;
      const orderItems: Partial<MartOrderItem>[] = [];

      for (const item of dto.items) {
        const product = await queryRunner.manager.findOne(Product, { where: { id: item.productId } });
        if (!product || !product.isAvailable) {
          throw new BadRequestException(`Product ${item.productId} is unavailable`);
        }
        if (product.stockQuantity < item.quantity) {
          throw new BadRequestException(`Insufficient stock for ${product.name}`);
        }

        const itemSubtotal = Number(product.price) * item.quantity;
        subtotal += itemSubtotal;

        orderItems.push({
          productId: product.id,
          name: product.name,
          quantity: item.quantity,
          unitPrice: Number(product.price),
          subtotal: itemSubtotal,
        });

        product.stockQuantity -= item.quantity;
        if (product.stockQuantity === 0) product.isAvailable = false;
        await queryRunner.manager.save(Product, product);
      }

      const deliveryFee = 15000;
      const platformFee = Math.round(subtotal * 0.05);
      const total = subtotal + deliveryFee + platformFee;

      const order = queryRunner.manager.create(MartOrder, {
        customerId,
        storeId: dto.storeId,
        status: MartOrderStatus.PENDING,
        deliveryAddress: dto.deliveryAddress,
        deliverySlot: dto.deliverySlotStart && dto.deliverySlotEnd
          ? { startTime: dto.deliverySlotStart, endTime: dto.deliverySlotEnd }
          : undefined,
        subtotal,
        deliveryFee,
        platformFee,
        total,
        paymentMethod: dto.paymentMethod || 'cash',
        substitutionPreference: dto.substitutionPreference,
      });

      const savedOrder = await queryRunner.manager.save(MartOrder, order);

      for (const item of orderItems) {
        const orderItem = queryRunner.manager.create(MartOrderItem, { ...item, orderId: savedOrder.id });
        await queryRunner.manager.save(MartOrderItem, orderItem);
      }

      await queryRunner.commitTransaction();
      return this.getOrder(savedOrder.id);
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async getOrder(orderId: string): Promise<MartOrder> {
    const order = await this.orderRepo.findOne({
      where: { id: orderId },
      relations: { store: true, deliveryPartner: true },
    });
    if (!order) throw new NotFoundException('Order not found');
    return order;
  }

  async processOrder(orderId: string, storeId: string): Promise<MartOrder> {
    const order = await this.getOrder(orderId);
    if (order.storeId !== storeId) throw new ForbiddenException('Not your store');
    if (order.status !== MartOrderStatus.PENDING && order.status !== MartOrderStatus.CONFIRMED) {
      throw new BadRequestException('Order cannot be processed');
    }
    order.status = MartOrderStatus.PICKING;
    return this.orderRepo.save(order);
  }

  async markReady(orderId: string, storeId: string): Promise<MartOrder> {
    const order = await this.getOrder(orderId);
    if (order.storeId !== storeId) throw new ForbiddenException('Not your store');
    if (order.status !== MartOrderStatus.PICKING) {
      throw new BadRequestException('Order must be in picking status');
    }
    order.status = MartOrderStatus.READY;
    order.readyAt = new Date();
    return this.orderRepo.save(order);
  }

  async deliverOrder(orderId: string, deliveryPartnerId: string): Promise<MartOrder> {
    const order = await this.getOrder(orderId);
    if (order.deliveryPartnerId !== deliveryPartnerId) throw new ForbiddenException('Not your delivery');
    if (order.status !== MartOrderStatus.OUT_FOR_DELIVERY) {
      throw new BadRequestException('Order must be out for delivery');
    }
    order.status = MartOrderStatus.DELIVERED;
    order.deliveredAt = new Date();
    return this.orderRepo.save(order);
  }

  async cancelOrder(orderId: string, userId: string, reason?: string): Promise<MartOrder> {
    const order = await this.getOrder(orderId);
    if (order.customerId !== userId) throw new ForbiddenException('Not your order');
    if (order.status === MartOrderStatus.DELIVERED || order.status === MartOrderStatus.CANCELLED) {
      throw new BadRequestException('Order cannot be cancelled');
    }

    // Restore stock
    const items = await this.itemRepo.find({ where: { orderId } });
    for (const item of items) {
      await this.productRepo.increment({ id: item.productId }, 'stockQuantity', item.quantity);
    }

    order.status = MartOrderStatus.CANCELLED;
    order.cancelledAt = new Date();
    return this.orderRepo.save(order);
  }

  async getHistory(userId: string, page = 1, limit = 20) {
    const [items, total] = await this.orderRepo.findAndCount({
      where: { customerId: userId },
      relations: { store: true },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });
    return { items, total, page, limit };
  }
}
