import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Payment } from '../../database/entities/payment.entity';
import { PaymentMethod } from '../../database/entities/payment-method.entity';
import { OrderType, PaymentMethodEnum, PaymentStatus } from './enums';
import { PaymentResponseDto } from './dto/payment-response.dto';
import { CreatePaymentMethodDto } from './dto/create-payment-method.dto';

@Injectable()
export class PaymentService {
  constructor(
    @InjectRepository(Payment)
    private readonly paymentRepository: Repository<Payment>,
    @InjectRepository(PaymentMethod)
    private readonly paymentMethodRepository: Repository<PaymentMethod>,
  ) {}

  async createPayment(
    orderType: OrderType,
    orderId: string,
    amount: number,
    method: PaymentMethodEnum,
    metadata?: Record<string, unknown>,
  ): Promise<PaymentResponseDto> {
    const existing = await this.paymentRepository.findOne({
      where: { orderId, orderType },
    });
    if (existing && existing.status === PaymentStatus.COMPLETED) {
      throw new BadRequestException('Payment already completed for this order');
    }

    const payment = this.paymentRepository.create({
      orderId,
      orderType,
      amount,
      method,
      status: PaymentStatus.PENDING,
      metadata,
    });

    const saved = await this.paymentRepository.save(payment);
    return this.toResponseDto(saved);
  }

  async updateStatus(
    paymentId: string,
    status: PaymentStatus,
    transactionId?: string,
  ): Promise<PaymentResponseDto> {
    const payment = await this.paymentRepository.findOne({
      where: { id: paymentId },
    });

    if (!payment) {
      throw new NotFoundException('Payment not found');
    }

    if (payment.status === PaymentStatus.COMPLETED) {
      throw new BadRequestException('Cannot update a completed payment');
    }

    if (payment.status === PaymentStatus.REFUNDED) {
      throw new BadRequestException('Cannot update a refunded payment');
    }

    const updatedPayment = {
      ...payment,
      status,
      ...(transactionId && { transactionId }),
    };

    const saved = await this.paymentRepository.save(updatedPayment);
    return this.toResponseDto(saved);
  }

  async getByOrder(
    orderType: OrderType,
    orderId: string,
  ): Promise<PaymentResponseDto> {
    const payment = await this.paymentRepository.findOne({
      where: { orderId, orderType },
    });

    if (!payment) {
      throw new NotFoundException('Payment not found for this order');
    }

    return this.toResponseDto(payment);
  }

  async getById(paymentId: string): Promise<Payment> {
    const payment = await this.paymentRepository.findOne({
      where: { id: paymentId },
    });

    if (!payment) {
      throw new NotFoundException('Payment not found');
    }

    return payment;
  }

  async createPaymentMethod(
    userId: string,
    dto: CreatePaymentMethodDto,
  ): Promise<PaymentMethod> {
    if (dto.isDefault) {
      await this.clearDefaultMethod(userId);
    }

    const method = this.paymentMethodRepository.create({
      userId,
      ...dto,
    });

    return this.paymentMethodRepository.save(method);
  }

  async listPaymentMethods(userId: string): Promise<PaymentMethod[]> {
    return this.paymentMethodRepository.find({
      where: { userId },
      order: { isDefault: 'DESC', createdAt: 'DESC' },
    });
  }

  async deletePaymentMethod(userId: string, methodId: string): Promise<void> {
    const method = await this.paymentMethodRepository.findOne({
      where: { id: methodId, userId },
    });

    if (!method) {
      throw new NotFoundException('Payment method not found');
    }

    await this.paymentMethodRepository.remove(method);
  }

  private async clearDefaultMethod(userId: string): Promise<void> {
    const defaults = await this.paymentMethodRepository.find({
      where: { userId, isDefault: true },
    });

    for (const method of defaults) {
      await this.paymentMethodRepository.save({ ...method, isDefault: false });
    }
  }

  private toResponseDto(payment: Payment): PaymentResponseDto {
    return {
      id: payment.id,
      orderId: payment.orderId,
      orderType: payment.orderType,
      amount: Number(payment.amount),
      method: payment.method,
      status: payment.status,
      transactionId: payment.transactionId,
      createdAt: payment.createdAt,
    };
  }
}
