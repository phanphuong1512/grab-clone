import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, BadRequestException } from '@nestjs/common';
import { FoodOrderService } from './food-order.service';
import { FoodOrder, FoodOrderStatus, PaymentStatus } from '../../database/entities/food-order.entity';
import { FoodOrderItem } from '../../database/entities/food-order-item.entity';

describe('FoodOrderService', () => {
  let service: FoodOrderService;
  let orderRepository: {
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let orderItemRepository: {
    find: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
  };

  const mockOrder: Partial<FoodOrder> = {
    id: 'order-1',
    customerId: 'customer-1',
    merchantId: 'merchant-1',
    deliveryPartnerId: undefined,
    status: FoodOrderStatus.PENDING,
    deliveryAddress: '123 Main St',
    subtotal: 17.98,
    deliveryFee: 2.99,
    platformFee: 0.90,
    discount: 0,
    tip: 2.00,
    total: 23.87,
    paymentMethod: 'credit_card',
    paymentStatus: PaymentStatus.PENDING,
    isGroupOrder: false,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  const mockOrderItems: Partial<FoodOrderItem>[] = [
    {
      id: 'oi-1',
      orderId: 'order-1',
      menuItemId: 'item-1',
      name: 'Spring Rolls',
      quantity: 2,
      unitPrice: 8.99,
      subtotal: 17.98,
    },
  ];

  const validPlaceOrderDto = {
    merchantId: 'merchant-1',
    items: [
      {
        menuItemId: 'item-1',
        name: 'Spring Rolls',
        quantity: 2,
        unitPrice: 8.99,
      },
    ],
    deliveryAddress: '123 Main St',
    paymentMethod: 'credit_card',
  };

  beforeEach(async () => {
    orderRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn(),
    };
    orderItemRepository = {
      find: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        FoodOrderService,
        { provide: getRepositoryToken(FoodOrder), useValue: orderRepository },
        { provide: getRepositoryToken(FoodOrderItem), useValue: orderItemRepository },
      ],
    }).compile();

    service = module.get<FoodOrderService>(FoodOrderService);
  });

  describe('placeOrder', () => {
    it('should place an order successfully', async () => {
      orderRepository.create.mockReturnValue(mockOrder);
      orderRepository.save.mockResolvedValue(mockOrder);
      orderItemRepository.create.mockReturnValue(mockOrderItems[0]);
      orderItemRepository.save.mockResolvedValue(mockOrderItems);

      const result = await service.placeOrder('customer-1', validPlaceOrderDto);

      expect(result).toEqual(mockOrder);
      expect(orderRepository.create).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'customer-1',
          merchantId: 'merchant-1',
          status: FoodOrderStatus.PENDING,
        }),
      );
      expect(orderRepository.save).toHaveBeenCalled();
      expect(orderItemRepository.save).toHaveBeenCalled();
    });

    it('should throw BadRequestException when items array is empty', async () => {
      const emptyItemsDto = { ...validPlaceOrderDto, items: [] };

      await expect(service.placeOrder('customer-1', emptyItemsDto)).rejects.toThrow(
        BadRequestException,
      );
    });

    it('should calculate subtotal correctly', async () => {
      orderRepository.create.mockImplementation((data) => data);
      orderRepository.save.mockImplementation(async (data) => ({ ...data, id: 'order-1' }));
      orderItemRepository.create.mockImplementation((data) => data);
      orderItemRepository.save.mockResolvedValue([]);

      await service.placeOrder('customer-1', validPlaceOrderDto);

      expect(orderRepository.create).toHaveBeenCalledWith(
        expect.objectContaining({
          subtotal: 17.98,
        }),
      );
    });

    it('should apply tip when provided', async () => {
      orderRepository.create.mockImplementation((data) => data);
      orderRepository.save.mockImplementation(async (data) => ({ ...data, id: 'order-1' }));
      orderItemRepository.create.mockImplementation((data) => data);
      orderItemRepository.save.mockResolvedValue([]);

      await service.placeOrder('customer-1', { ...validPlaceOrderDto, tip: 5.0 });

      expect(orderRepository.create).toHaveBeenCalledWith(
        expect.objectContaining({ tip: 5.0 }),
      );
    });
  });

  describe('getOrder', () => {
    it('should return order with items', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);
      orderItemRepository.find.mockResolvedValue(mockOrderItems);

      const result = await service.getOrder('order-1');

      expect(result.id).toBe('order-1');
      expect(result.items).toHaveLength(1);
    });

    it('should throw NotFoundException when order not found', async () => {
      orderRepository.findOne.mockResolvedValue(null);

      await expect(service.getOrder('nonexistent')).rejects.toThrow(NotFoundException);
    });
  });

  describe('confirmOrder', () => {
    it('should confirm a pending order', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);
      orderRepository.save.mockResolvedValue({
        ...mockOrder,
        status: FoodOrderStatus.CONFIRMED,
        confirmedAt: new Date(),
      });

      const result = await service.confirmOrder('order-1', 'merchant-1');

      expect(result.status).toBe(FoodOrderStatus.CONFIRMED);
      expect(result.confirmedAt).toBeDefined();
    });

    it('should throw BadRequestException for wrong merchant', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);

      await expect(service.confirmOrder('order-1', 'wrong-merchant')).rejects.toThrow(
        BadRequestException,
      );
    });

    it('should throw BadRequestException for invalid status transition', async () => {
      const deliveredOrder = { ...mockOrder, status: FoodOrderStatus.DELIVERED };
      orderRepository.findOne.mockResolvedValue(deliveredOrder);

      await expect(service.confirmOrder('order-1', 'merchant-1')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('markReady', () => {
    it('should mark order as ready when preparing', async () => {
      const preparingOrder = { ...mockOrder, status: FoodOrderStatus.PREPARING };
      orderRepository.findOne.mockResolvedValue(preparingOrder);
      orderRepository.save.mockResolvedValue({
        ...preparingOrder,
        status: FoodOrderStatus.READY,
        readyAt: new Date(),
      });

      const result = await service.markReady('order-1', 'merchant-1');

      expect(result.status).toBe(FoodOrderStatus.READY);
    });

    it('should throw BadRequestException when order is not preparing', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);

      await expect(service.markReady('order-1', 'merchant-1')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('pickupOrder', () => {
    it('should mark order as picked up when ready', async () => {
      const readyOrder = { ...mockOrder, status: FoodOrderStatus.READY };
      orderRepository.findOne.mockResolvedValue(readyOrder);
      orderRepository.save.mockResolvedValue({
        ...readyOrder,
        status: FoodOrderStatus.PICKED_UP,
        deliveryPartnerId: 'driver-1',
        pickedUpAt: new Date(),
      });

      const result = await service.pickupOrder('order-1', 'driver-1');

      expect(result.status).toBe(FoodOrderStatus.PICKED_UP);
      expect(result.deliveryPartnerId).toBe('driver-1');
    });
  });

  describe('deliverOrder', () => {
    it('should mark order as delivered with photo proof', async () => {
      const onTheWayOrder = {
        ...mockOrder,
        status: FoodOrderStatus.ON_THE_WAY,
        deliveryPartnerId: 'driver-1',
      };
      orderRepository.findOne.mockResolvedValue(onTheWayOrder);
      orderRepository.save.mockResolvedValue({
        ...onTheWayOrder,
        status: FoodOrderStatus.DELIVERED,
        deliveredAt: new Date(),
        photoProofUrl: 'https://example.com/photo.jpg',
        paymentStatus: PaymentStatus.PAID,
      });

      const result = await service.deliverOrder('order-1', 'driver-1', 'https://example.com/photo.jpg');

      expect(result.status).toBe(FoodOrderStatus.DELIVERED);
      expect(result.photoProofUrl).toBe('https://example.com/photo.jpg');
      expect(result.paymentStatus).toBe(PaymentStatus.PAID);
    });

    it('should throw BadRequestException for wrong delivery partner', async () => {
      const onTheWayOrder = {
        ...mockOrder,
        status: FoodOrderStatus.ON_THE_WAY,
        deliveryPartnerId: 'driver-1',
      };
      orderRepository.findOne.mockResolvedValue(onTheWayOrder);

      await expect(service.deliverOrder('order-1', 'wrong-driver')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('cancelOrder', () => {
    it('should cancel a pending order by customer', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);
      orderRepository.save.mockResolvedValue({
        ...mockOrder,
        status: FoodOrderStatus.CANCELLED,
        cancelledAt: new Date(),
      });

      const result = await service.cancelOrder('order-1', 'customer-1', 'Changed my mind');

      expect(result.status).toBe(FoodOrderStatus.CANCELLED);
    });

    it('should cancel a pending order by merchant', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);
      orderRepository.save.mockResolvedValue({
        ...mockOrder,
        status: FoodOrderStatus.CANCELLED,
        cancelledAt: new Date(),
      });

      const result = await service.cancelOrder('order-1', 'merchant-1', 'Store closed');

      expect(result.status).toBe(FoodOrderStatus.CANCELLED);
    });

    it('should throw BadRequestException for unauthorized user', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);

      await expect(service.cancelOrder('order-1', 'random-user', 'reason')).rejects.toThrow(
        BadRequestException,
      );
    });

    it('should throw BadRequestException when reason is empty', async () => {
      orderRepository.findOne.mockResolvedValue(mockOrder);

      await expect(service.cancelOrder('order-1', 'customer-1', '')).rejects.toThrow(
        BadRequestException,
      );
    });

    it('should throw BadRequestException for already delivered order', async () => {
      const deliveredOrder = { ...mockOrder, status: FoodOrderStatus.DELIVERED };
      orderRepository.findOne.mockResolvedValue(deliveredOrder);

      await expect(service.cancelOrder('order-1', 'customer-1', 'reason')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('getHistory', () => {
    it('should return paginated order history', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[mockOrder], 1]),
      };

      orderRepository.createQueryBuilder.mockReturnValue(mockQb);

      const result = await service.getHistory('customer-1', { page: 1, limit: 20 });

      expect(result).toEqual({ data: [mockOrder], total: 1 });
      expect(mockQb.where).toHaveBeenCalledWith(
        'order.customerId = :userId',
        { userId: 'customer-1' },
      );
    });

    it('should filter by status when provided', async () => {
      const mockQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        skip: jest.fn().mockReturnThis(),
        take: jest.fn().mockReturnThis(),
        getManyAndCount: jest.fn().mockResolvedValue([[], 0]),
      };

      orderRepository.createQueryBuilder.mockReturnValue(mockQb);

      await service.getHistory('customer-1', {
        status: FoodOrderStatus.DELIVERED,
        page: 1,
        limit: 20,
      });

      expect(mockQb.andWhere).toHaveBeenCalledWith(
        'order.status = :status',
        { status: FoodOrderStatus.DELIVERED },
      );
    });
  });
});
