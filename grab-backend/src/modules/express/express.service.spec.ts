import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, BadRequestException, ForbiddenException } from '@nestjs/common';
import { ExpressService } from './express.service';
import {
  ExpressOrder,
  ExpressOrderStatus,
  ParcelType,
  ExpressPaymentMethod,
  ExpressPaymentStatus,
} from '../../database/entities/express-order.entity';

describe('ExpressService', () => {
  let service: ExpressService;
  let expressOrderRepository: {
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
    findAndCount: jest.Mock;
  };

  beforeEach(async () => {
    expressOrderRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      findAndCount: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ExpressService,
        {
          provide: getRepositoryToken(ExpressOrder),
          useValue: expressOrderRepository,
        },
      ],
    }).compile();

    service = module.get<ExpressService>(ExpressService);
  });

  describe('estimatePrice', () => {
    it('should calculate price correctly for document parcel', async () => {
      const dto = {
        pickupLocation: { latitude: 1.3521, longitude: 103.8198 },
        dropoffLocation: { latitude: 1.3521, longitude: 103.8298 },
        parcelType: ParcelType.DOCUMENT,
        parcelWeight: 0.5,
      };

      const result = await service.estimatePrice(dto);

      expect(result).toHaveProperty('estimatedPrice');
      expect(result).toHaveProperty('deliveryFee');
      expect(result.estimatedPrice).toBeGreaterThan(0);
      expect(result.deliveryFee).toBeGreaterThan(0);
    });

    it('should apply correct multiplier for different parcel types', async () => {
      const baseDto = {
        pickupLocation: { latitude: 1.3521, longitude: 103.8198 },
        dropoffLocation: { latitude: 1.3521, longitude: 103.8298 },
      };

      const documentPrice = await service.estimatePrice({
        ...baseDto,
        parcelType: ParcelType.DOCUMENT,
      });

      const largePrice = await service.estimatePrice({
        ...baseDto,
        parcelType: ParcelType.LARGE,
      });

      expect(largePrice.estimatedPrice).toBeGreaterThan(documentPrice.estimatedPrice);
    });

    it('should charge more for longer distances', async () => {
      const shortDistance = {
        pickupLocation: { latitude: 1.3521, longitude: 103.8198 },
        dropoffLocation: { latitude: 1.3521, longitude: 103.8298 },
        parcelType: ParcelType.DOCUMENT,
      };

      const longDistance = {
        pickupLocation: { latitude: 1.3521, longitude: 103.8198 },
        dropoffLocation: { latitude: 1.4521, longitude: 103.9198 },
        parcelType: ParcelType.DOCUMENT,
      };

      const shortPrice = await service.estimatePrice(shortDistance);
      const longPrice = await service.estimatePrice(longDistance);

      expect(longPrice.estimatedPrice).toBeGreaterThan(shortPrice.estimatedPrice);
    });
  });

  describe('createOrder', () => {
    it('should create order successfully', async () => {
      const userId = 'user-123';
      const dto = {
        pickupLocation: { latitude: 1.3521, longitude: 103.8198 },
        pickupAddress: '123 Pickup Street',
        dropoffLocation: { latitude: 1.3621, longitude: 103.8298 },
        dropoffAddress: '456 Dropoff Avenue',
        parcelType: ParcelType.SMALL,
        parcelWeight: 2.5,
        recipientName: 'John Doe',
        recipientPhone: '+6591234567',
        paymentMethod: ExpressPaymentMethod.CARD,
      };

      const mockOrder = {
        id: 'order-123',
        customerId: userId,
        ...dto,
        status: ExpressOrderStatus.REQUESTED,
        paymentStatus: ExpressPaymentStatus.PENDING,
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      expressOrderRepository.create.mockReturnValue(mockOrder);
      expressOrderRepository.save.mockResolvedValue(mockOrder);

      const result = await service.createOrder(userId, dto);

      expect(result).toHaveProperty('id');
      expect(result.customerId).toBe(userId);
      expect(result.status).toBe(ExpressOrderStatus.REQUESTED);
      expect(expressOrderRepository.create).toHaveBeenCalled();
      expect(expressOrderRepository.save).toHaveBeenCalled();
    });

    it('should calculate estimated price during order creation', async () => {
      const userId = 'user-123';
      const dto = {
        pickupLocation: { latitude: 1.3521, longitude: 103.8198 },
        pickupAddress: '123 Pickup Street',
        dropoffLocation: { latitude: 1.3621, longitude: 103.8298 },
        dropoffAddress: '456 Dropoff Avenue',
        parcelType: ParcelType.MEDIUM,
        parcelWeight: 5.0,
        recipientName: 'John Doe',
        recipientPhone: '+6591234567',
        paymentMethod: ExpressPaymentMethod.CASH,
        codAmount: 50,
      };

      expressOrderRepository.create.mockImplementation((data) => data);
      expressOrderRepository.save.mockImplementation((data) => Promise.resolve({ ...data, id: 'order-123' }));

      const result = await service.createOrder(userId, dto);

      expect(result.estimatedPrice).toBeGreaterThan(0);
      expect(result.deliveryFee).toBeGreaterThan(0);
      expect(result.codAmount).toBe(50);
    });
  });

  describe('getOrder', () => {
    it('should return order if found', async () => {
      const orderId = 'order-123';
      const mockOrder = {
        id: orderId,
        customerId: 'user-123',
        status: ExpressOrderStatus.REQUESTED,
      };

      expressOrderRepository.findOne.mockResolvedValue(mockOrder);

      const result = await service.getOrder(orderId);

      expect(result.id).toBe(orderId);
    });

    it('should throw NotFoundException if order not found', async () => {
      expressOrderRepository.findOne.mockResolvedValue(null);

      await expect(service.getOrder('non-existent')).rejects.toThrow(NotFoundException);
    });
  });

  describe('acceptOrder', () => {
    it('should accept order successfully', async () => {
      const deliveryPartnerId = 'driver-123';
      const orderId = 'order-123';

      expressOrderRepository.findOne.mockResolvedValue({
        id: orderId,
        status: ExpressOrderStatus.REQUESTED,
      });

      expressOrderRepository.save.mockResolvedValue({
        id: orderId,
        status: ExpressOrderStatus.ASSIGNED,
        deliveryPartnerId,
        assignedAt: new Date(),
      });

      const result = await service.acceptOrder(deliveryPartnerId, orderId);

      expect(result.status).toBe(ExpressOrderStatus.ASSIGNED);
      expect(result.deliveryPartnerId).toBe(deliveryPartnerId);
    });

    it('should throw BadRequestException if order not in requested status', async () => {
      expressOrderRepository.findOne.mockResolvedValue({
        id: 'order-123',
        status: ExpressOrderStatus.ASSIGNED,
      });

      await expect(service.acceptOrder('driver-123', 'order-123')).rejects.toThrow(BadRequestException);
    });
  });

  describe('markPickedUp', () => {
    it('should mark order as picked up', async () => {
      const deliveryPartnerId = 'driver-123';
      const orderId = 'order-123';

      expressOrderRepository.findOne.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.ASSIGNED,
      });

      expressOrderRepository.save.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.PICKED_UP,
        pickedUpAt: new Date(),
      });

      const result = await service.markPickedUp(deliveryPartnerId, orderId);

      expect(result.status).toBe(ExpressOrderStatus.PICKED_UP);
    });

    it('should throw ForbiddenException if not assigned to order', async () => {
      expressOrderRepository.findOne.mockResolvedValue({
        id: 'order-123',
        deliveryPartnerId: 'other-driver',
        status: ExpressOrderStatus.ASSIGNED,
      });

      await expect(service.markPickedUp('driver-123', 'order-123')).rejects.toThrow(ForbiddenException);
    });
  });

  describe('markInTransit', () => {
    it('should mark order as in transit', async () => {
      const deliveryPartnerId = 'driver-123';
      const orderId = 'order-123';

      expressOrderRepository.findOne.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.PICKED_UP,
      });

      expressOrderRepository.save.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.IN_TRANSIT,
        inTransitAt: new Date(),
      });

      const result = await service.markInTransit(deliveryPartnerId, orderId);

      expect(result.status).toBe(ExpressOrderStatus.IN_TRANSIT);
    });
  });

  describe('markDelivered', () => {
    it('should mark order as delivered with photo proof', async () => {
      const deliveryPartnerId = 'driver-123';
      const orderId = 'order-123';
      const photoUrl = 'https://example.com/photo.jpg';

      expressOrderRepository.findOne.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.IN_TRANSIT,
        estimatedPrice: 15.50,
        codAmount: 0,
      });

      expressOrderRepository.save.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.DELIVERED,
        deliveredAt: new Date(),
        photoProofUrl: photoUrl,
        actualPrice: 15.50,
        paymentStatus: ExpressPaymentStatus.PAID,
      });

      const result = await service.markDelivered(deliveryPartnerId, orderId, photoUrl);

      expect(result.status).toBe(ExpressOrderStatus.DELIVERED);
      expect(result.photoProofUrl).toBe(photoUrl);
      expect(result.paymentStatus).toBe(ExpressPaymentStatus.PAID);
    });

    it('should require signature for COD deliveries', async () => {
      expressOrderRepository.findOne.mockResolvedValue({
        id: 'order-123',
        deliveryPartnerId: 'driver-123',
        status: ExpressOrderStatus.IN_TRANSIT,
        codAmount: 50,
      });

      await expect(
        service.markDelivered('driver-123', 'order-123', 'photo.jpg')
      ).rejects.toThrow(BadRequestException);
    });

    it('should accept delivery with signature for COD', async () => {
      const deliveryPartnerId = 'driver-123';
      const orderId = 'order-123';

      expressOrderRepository.findOne.mockResolvedValue({
        id: orderId,
        deliveryPartnerId,
        status: ExpressOrderStatus.IN_TRANSIT,
        estimatedPrice: 100,
        codAmount: 50,
      });

      expressOrderRepository.save.mockResolvedValue({
        id: orderId,
        status: ExpressOrderStatus.DELIVERED,
        deliveredAt: new Date(),
        photoProofUrl: 'photo.jpg',
        signatureUrl: 'signature.jpg',
        actualPrice: 100,
        paymentStatus: ExpressPaymentStatus.PAID,
      });

      const result = await service.markDelivered(
        deliveryPartnerId,
        orderId,
        'photo.jpg',
        'signature.jpg'
      );

      expect(result.status).toBe(ExpressOrderStatus.DELIVERED);
      expect(result.signatureUrl).toBe('signature.jpg');
    });
  });

  describe('cancelOrder', () => {
    it('should cancel order successfully', async () => {
      const userId = 'user-123';
      const orderId = 'order-123';

      expressOrderRepository.findOne.mockResolvedValue({
        id: orderId,
        customerId: userId,
        status: ExpressOrderStatus.REQUESTED,
      });

      expressOrderRepository.save.mockResolvedValue({
        id: orderId,
        customerId: userId,
        status: ExpressOrderStatus.CANCELLED,
        cancelledAt: new Date(),
      });

      const result = await service.cancelOrder(userId, orderId);

      expect(result.status).toBe(ExpressOrderStatus.CANCELLED);
    });

    it('should throw ForbiddenException if not order owner', async () => {
      expressOrderRepository.findOne.mockResolvedValue({
        id: 'order-123',
        customerId: 'other-user',
        status: ExpressOrderStatus.REQUESTED,
      });

      await expect(service.cancelOrder('user-123', 'order-123')).rejects.toThrow(ForbiddenException);
    });

    it('should not allow cancelling delivered orders', async () => {
      expressOrderRepository.findOne.mockResolvedValue({
        id: 'order-123',
        customerId: 'user-123',
        status: ExpressOrderStatus.DELIVERED,
      });

      await expect(service.cancelOrder('user-123', 'order-123')).rejects.toThrow(BadRequestException);
    });
  });

  describe('getHistory', () => {
    it('should return paginated order history', async () => {
      const userId = 'user-123';
      const mockOrders = [
        { id: 'order-1', status: ExpressOrderStatus.DELIVERED },
        { id: 'order-2', status: ExpressOrderStatus.CANCELLED },
      ];

      expressOrderRepository.findAndCount.mockResolvedValue([mockOrders, 2]);

      const result = await service.getHistory(userId, { page: 1, limit: 10 });

      expect(result.orders).toHaveLength(2);
      expect(result.total).toBe(2);
    });

    it('should filter by status', async () => {
      const userId = 'user-123';

      expressOrderRepository.findAndCount.mockResolvedValue([[], 0]);

      await service.getHistory(userId, { status: ExpressOrderStatus.DELIVERED });

      expect(expressOrderRepository.findAndCount).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({ status: ExpressOrderStatus.DELIVERED }),
        })
      );
    });
  });
});
