import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, BadRequestException } from '@nestjs/common';
import { PaymentService } from '../../src/modules/payment/payment.service';
import { Payment } from '../../src/database/entities/payment.entity';
import { PaymentMethod } from '../../src/database/entities/payment-method.entity';
import {
  OrderType,
  PaymentMethodEnum,
  PaymentStatus,
  SavedMethodType,
} from '../../src/modules/payment/enums';

describe('PaymentService', () => {
  let service: PaymentService;
  let paymentRepository: {
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
  };
  let paymentMethodRepository: {
    find: jest.Mock;
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
    remove: jest.Mock;
  };

  const PAYMENT_ID = 'payment-1';
  const USER_ID = 'user-1';

  beforeEach(async () => {
    paymentRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };

    paymentMethodRepository = {
      find: jest.fn(),
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      remove: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        PaymentService,
        {
          provide: getRepositoryToken(Payment),
          useValue: paymentRepository,
        },
        {
          provide: getRepositoryToken(PaymentMethod),
          useValue: paymentMethodRepository,
        },
      ],
    }).compile();

    service = module.get<PaymentService>(PaymentService);
  });

  describe('createPayment', () => {
    it('should create a new payment', async () => {
      const paymentEntity = {
        id: PAYMENT_ID,
        orderId: 'order-1',
        orderType: OrderType.RIDE,
        amount: 75000,
        method: PaymentMethodEnum.WALLET,
        status: PaymentStatus.PENDING,
        createdAt: new Date(),
      };

      paymentRepository.findOne.mockResolvedValue(null);
      paymentRepository.create.mockReturnValue(paymentEntity);
      paymentRepository.save.mockResolvedValue(paymentEntity);

      const result = await service.createPayment(
        OrderType.RIDE,
        'order-1',
        75000,
        PaymentMethodEnum.WALLET,
      );

      expect(result.id).toBe(PAYMENT_ID);
      expect(result.status).toBe(PaymentStatus.PENDING);
      expect(result.amount).toBe(75000);
    });

    it('should throw if payment already completed for order', async () => {
      paymentRepository.findOne.mockResolvedValue({
        id: PAYMENT_ID,
        status: PaymentStatus.COMPLETED,
      });

      await expect(
        service.createPayment(
          OrderType.RIDE,
          'order-1',
          75000,
          PaymentMethodEnum.WALLET,
        ),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('updateStatus', () => {
    it('should update payment status', async () => {
      const payment = {
        id: PAYMENT_ID,
        orderId: 'order-1',
        orderType: OrderType.RIDE,
        amount: 75000,
        method: PaymentMethodEnum.WALLET,
        status: PaymentStatus.PENDING,
        createdAt: new Date(),
      };

      paymentRepository.findOne.mockResolvedValue(payment);
      paymentRepository.save.mockResolvedValue({
        ...payment,
        status: PaymentStatus.COMPLETED,
        transactionId: 'txn-123',
      });

      const result = await service.updateStatus(
        PAYMENT_ID,
        PaymentStatus.COMPLETED,
        'txn-123',
      );

      expect(result.status).toBe(PaymentStatus.COMPLETED);
    });

    it('should throw if payment not found', async () => {
      paymentRepository.findOne.mockResolvedValue(null);

      await expect(
        service.updateStatus('unknown', PaymentStatus.COMPLETED),
      ).rejects.toThrow(NotFoundException);
    });

    it('should throw if trying to update a completed payment', async () => {
      paymentRepository.findOne.mockResolvedValue({
        id: PAYMENT_ID,
        status: PaymentStatus.COMPLETED,
      });

      await expect(
        service.updateStatus(PAYMENT_ID, PaymentStatus.FAILED),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if trying to update a refunded payment', async () => {
      paymentRepository.findOne.mockResolvedValue({
        id: PAYMENT_ID,
        status: PaymentStatus.REFUNDED,
      });

      await expect(
        service.updateStatus(PAYMENT_ID, PaymentStatus.COMPLETED),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('getByOrder', () => {
    it('should return payment for an order', async () => {
      const payment = {
        id: PAYMENT_ID,
        orderId: 'order-1',
        orderType: OrderType.RIDE,
        amount: 75000,
        method: PaymentMethodEnum.WALLET,
        status: PaymentStatus.COMPLETED,
        createdAt: new Date(),
      };

      paymentRepository.findOne.mockResolvedValue(payment);

      const result = await service.getByOrder(OrderType.RIDE, 'order-1');

      expect(result.id).toBe(PAYMENT_ID);
    });

    it('should throw if payment not found for order', async () => {
      paymentRepository.findOne.mockResolvedValue(null);

      await expect(
        service.getByOrder(OrderType.RIDE, 'unknown-order'),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('createPaymentMethod', () => {
    it('should create a payment method', async () => {
      const method = {
        id: 'method-1',
        userId: USER_ID,
        type: SavedMethodType.CARD,
        cardLast4: '4242',
        cardBrand: 'Visa',
        isDefault: false,
      };

      paymentMethodRepository.create.mockReturnValue(method);
      paymentMethodRepository.save.mockResolvedValue(method);

      const result = await service.createPaymentMethod(USER_ID, {
        type: SavedMethodType.CARD,
        cardLast4: '4242',
        cardBrand: 'Visa',
      });

      expect(result).toEqual(method);
    });

    it('should clear existing defaults when setting new default', async () => {
      const existingDefault = {
        id: 'method-old',
        userId: USER_ID,
        isDefault: true,
      };
      const newMethod = {
        id: 'method-new',
        userId: USER_ID,
        type: SavedMethodType.CARD,
        isDefault: true,
      };

      paymentMethodRepository.find.mockResolvedValue([existingDefault]);
      paymentMethodRepository.save.mockResolvedValueOnce({
        ...existingDefault,
        isDefault: false,
      });
      paymentMethodRepository.create.mockReturnValue(newMethod);
      paymentMethodRepository.save.mockResolvedValueOnce(newMethod);

      const result = await service.createPaymentMethod(USER_ID, {
        type: SavedMethodType.CARD,
        cardLast4: '4242',
        cardBrand: 'Visa',
        isDefault: true,
      });

      expect(result.isDefault).toBe(true);
      expect(paymentMethodRepository.save).toHaveBeenCalledWith(
        expect.objectContaining({ isDefault: false }),
      );
    });
  });

  describe('listPaymentMethods', () => {
    it('should return user payment methods', async () => {
      const methods = [
        { id: 'method-1', userId: USER_ID, type: SavedMethodType.CARD },
        {
          id: 'method-2',
          userId: USER_ID,
          type: SavedMethodType.BANK_ACCOUNT,
        },
      ];

      paymentMethodRepository.find.mockResolvedValue(methods);

      const result = await service.listPaymentMethods(USER_ID);

      expect(result).toEqual(methods);
      expect(result).toHaveLength(2);
    });
  });

  describe('deletePaymentMethod', () => {
    it('should delete a payment method', async () => {
      const method = {
        id: 'method-1',
        userId: USER_ID,
        type: SavedMethodType.CARD,
      };

      paymentMethodRepository.findOne.mockResolvedValue(method);
      paymentMethodRepository.remove.mockResolvedValue(undefined);

      await service.deletePaymentMethod(USER_ID, 'method-1');

      expect(paymentMethodRepository.remove).toHaveBeenCalledWith(method);
    });

    it('should throw if method not found', async () => {
      paymentMethodRepository.findOne.mockResolvedValue(null);

      await expect(
        service.deletePaymentMethod(USER_ID, 'unknown'),
      ).rejects.toThrow(NotFoundException);
    });
  });
});
