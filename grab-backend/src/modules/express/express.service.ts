import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import {
  ExpressOrder,
  ExpressOrderStatus,
  ParcelType,
  ExpressPaymentStatus,
} from '../../database/entities/express-order.entity';
import { CreateExpressOrderDto } from './dto/create-express-order.dto';
import { PriceEstimateDto } from './dto/price-estimate.dto';
import { ExpressOrderResponseDto } from './dto/express-order-response.dto';

@Injectable()
export class ExpressService {
  private readonly BASE_FEE = 2.0;
  private readonly PER_KM_RATE = 0.5;
  private readonly PARCEL_MULTIPLIERS: Record<ParcelType, number> = {
    [ParcelType.DOCUMENT]: 1.0,
    [ParcelType.SMALL]: 1.2,
    [ParcelType.MEDIUM]: 1.5,
    [ParcelType.LARGE]: 2.0,
    [ParcelType.FRAGILE]: 1.8,
  };

  constructor(
    @InjectRepository(ExpressOrder)
    private readonly expressOrderRepository: Repository<ExpressOrder>,
  ) {}

  async estimatePrice(dto: PriceEstimateDto): Promise<{ estimatedPrice: number; deliveryFee: number }> {
    const distance = this.calculateDistance(
      dto.pickupLocation.latitude,
      dto.pickupLocation.longitude,
      dto.dropoffLocation.latitude,
      dto.dropoffLocation.longitude,
    );

    const distanceFee = distance * this.PER_KM_RATE;
    const multiplier = this.PARCEL_MULTIPLIERS[ dto.parcelType] || 1.0;
    const deliveryFee = (this.BASE_FEE + distanceFee) * multiplier;
    const estimatedPrice = deliveryFee;

    return {
      estimatedPrice: Math.round(estimatedPrice * 100) / 100,
      deliveryFee: Math.round(deliveryFee * 100) / 100,
    };
  }

  async createOrder(userId: string, dto: CreateExpressOrderDto): Promise<ExpressOrderResponseDto> {
    const estimate = await this.estimatePrice({
      pickupLocation: dto.pickupLocation,
      dropoffLocation: dto.dropoffLocation,
      parcelType: dto.parcelType,
      parcelWeight: dto.parcelWeight,
    });

    const pickupLocationWKT = `POINT(${dto.pickupLocation.longitude} ${dto.pickupLocation.latitude})`;
    const dropoffLocationWKT = `POINT(${dto.dropoffLocation.longitude} ${dto.dropoffLocation.latitude})`;

    const order = this.expressOrderRepository.create({
      customerId: userId,
      pickupLocation: pickupLocationWKT,
      pickupAddress: dto.pickupAddress,
      dropoffLocation: dropoffLocationWKT,
      dropoffAddress: dto.dropoffAddress,
      parcelType: dto.parcelType,
      parcelWeight: dto.parcelWeight,
      parcelDescription: dto.parcelDescription,
      estimatedPrice: estimate.estimatedPrice,
      deliveryFee: estimate.deliveryFee,
      insuranceAmount: dto.insuranceAmount || 0,
      codAmount: dto.codAmount || 0,
      recipientName: dto.recipientName,
      recipientPhone: dto.recipientPhone,
      paymentMethod: dto.paymentMethod,
      paymentStatus: ExpressPaymentStatus.PENDING,
    });

    const savedOrder = await this.expressOrderRepository.save(order);
    return this.mapToResponseDto(savedOrder);
  }

  async getOrder(orderId: string): Promise<ExpressOrderResponseDto> {
    const order = await this.expressOrderRepository.findOne({
      where: { id: orderId },
    });

    if (!order) {
      throw new NotFoundException('Express order not found');
    }

    return this.mapToResponseDto(order);
  }

  async acceptOrder(deliveryPartnerId: string, orderId: string): Promise<ExpressOrderResponseDto> {
    const order = await this.findOrderById(orderId);

    if (order.status !== ExpressOrderStatus.REQUESTED) {
      throw new BadRequestException('Order is not in requested status');
    }

    const updatedOrder = await this.expressOrderRepository.save({
      ...order,
      deliveryPartnerId,
      status: ExpressOrderStatus.ASSIGNED,
      assignedAt: new Date(),
    });

    return this.mapToResponseDto(updatedOrder);
  }

  async markPickedUp(deliveryPartnerId: string, orderId: string): Promise<ExpressOrderResponseDto> {
    const order = await this.findOrderById(orderId);

    if (order.deliveryPartnerId !== deliveryPartnerId) {
      throw new ForbiddenException('You are not assigned to this order');
    }

    if (order.status !== ExpressOrderStatus.ASSIGNED) {
      throw new BadRequestException('Order is not in assigned status');
    }

    const updatedOrder = await this.expressOrderRepository.save({
      ...order,
      status: ExpressOrderStatus.PICKED_UP,
      pickedUpAt: new Date(),
    });

    return this.mapToResponseDto(updatedOrder);
  }

  async markInTransit(deliveryPartnerId: string, orderId: string): Promise<ExpressOrderResponseDto> {
    const order = await this.findOrderById(orderId);

    if (order.deliveryPartnerId !== deliveryPartnerId) {
      throw new ForbiddenException('You are not assigned to this order');
    }

    if (order.status !== ExpressOrderStatus.PICKED_UP) {
      throw new BadRequestException('Order is not in picked up status');
    }

    const updatedOrder = await this.expressOrderRepository.save({
      ...order,
      status: ExpressOrderStatus.IN_TRANSIT,
      inTransitAt: new Date(),
    });

    return this.mapToResponseDto(updatedOrder);
  }

  async markDelivered(
    deliveryPartnerId: string,
    orderId: string,
    photoUrl: string,
    signatureUrl?: string,
  ): Promise<ExpressOrderResponseDto> {
    const order = await this.findOrderById(orderId);

    if (order.deliveryPartnerId !== deliveryPartnerId) {
      throw new ForbiddenException('You are not assigned to this order');
    }

    if (order.status !== ExpressOrderStatus.IN_TRANSIT) {
      throw new BadRequestException('Order is not in transit status');
    }

    if (order.codAmount > 0 && !signatureUrl) {
      throw new BadRequestException('Signature is required for COD deliveries');
    }

    const updatedOrder = await this.expressOrderRepository.save({
      ...order,
      status: ExpressOrderStatus.DELIVERED,
      deliveredAt: new Date(),
      photoProofUrl: photoUrl,
      signatureUrl,
      actualPrice: order.estimatedPrice,
      paymentStatus: ExpressPaymentStatus.PAID,
    });

    return this.mapToResponseDto(updatedOrder);
  }

  async cancelOrder(userId: string, orderId: string): Promise<ExpressOrderResponseDto> {
    const order = await this.findOrderById(orderId);

    if (order.customerId !== userId) {
      throw new ForbiddenException('You can only cancel your own orders');
    }

    if ([ExpressOrderStatus.DELIVERED, ExpressOrderStatus.CANCELLED].includes(order.status)) {
      throw new BadRequestException('Order cannot be cancelled');
    }

    const updatedOrder = await this.expressOrderRepository.save({
      ...order,
      status: ExpressOrderStatus.CANCELLED,
      cancelledAt: new Date(),
    });

    return this.mapToResponseDto(updatedOrder);
  }

  async getHistory(
    userId: string,
    filters?: { status?: ExpressOrderStatus; page?: number; limit?: number },
  ): Promise<{ orders: ExpressOrderResponseDto[]; total: number }> {
    const page = filters?.page || 1;
    const limit = filters?.limit || 10;
    const skip = (page - 1) * limit;

    const where: any = { customerId: userId };
    if (filters?.status) {
      where.status = filters.status;
    }

    const [orders, total] = await this.expressOrderRepository.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      skip,
      take: limit,
    });

    return {
      orders: orders.map((order) => this.mapToResponseDto(order)),
      total,
    };
  }

  private async findOrderById(orderId: string): Promise<ExpressOrder> {
    const order = await this.expressOrderRepository.findOne({
      where: { id: orderId },
    });

    if (!order) {
      throw new NotFoundException('Express order not found');
    }

    return order;
  }

  private calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371;
    const dLat = this.toRadians(lat2 - lat1);
    const dLon = this.toRadians(lon2 - lon1);
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(this.toRadians(lat1)) * Math.cos(this.toRadians(lat2)) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  private toRadians(degrees: number): number {
    return degrees * (Math.PI / 180);
  }

  private mapToResponseDto(order: ExpressOrder): ExpressOrderResponseDto {
    return {
      id: order.id,
      customerId: order.customerId,
      deliveryPartnerId: order.deliveryPartnerId,
      status: order.status,
      pickupAddress: order.pickupAddress,
      dropoffAddress: order.dropoffAddress,
      parcelType: order.parcelType,
      parcelWeight: order.parcelWeight,
      parcelDescription: order.parcelDescription,
      estimatedPrice: order.estimatedPrice,
      actualPrice: order.actualPrice,
      deliveryFee: order.deliveryFee,
      insuranceAmount: order.insuranceAmount,
      codAmount: order.codAmount,
      recipientName: order.recipientName,
      recipientPhone: order.recipientPhone,
      paymentMethod: order.paymentMethod,
      paymentStatus: order.paymentStatus,
      photoProofUrl: order.photoProofUrl,
      signatureUrl: order.signatureUrl,
      assignedAt: order.assignedAt,
      pickedUpAt: order.pickedUpAt,
      inTransitAt: order.inTransitAt,
      deliveredAt: order.deliveredAt,
      cancelledAt: order.cancelledAt,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
    };
  }
}
