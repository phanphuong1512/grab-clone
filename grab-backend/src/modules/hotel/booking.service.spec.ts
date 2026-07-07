import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import {
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { BookingService } from './booking.service';
import {
  HotelBooking,
  BookingStatus,
  PaymentStatus,
} from '../../database/entities/hotel-booking.entity';
import { HotelRoom, RoomType, BedType } from '../../database/entities/hotel-room.entity';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { CreateBookingDto } from './dto/create-booking.dto';

describe('BookingService', () => {
  let service: BookingService;
  let bookingRepository: {
    find: jest.Mock;
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let roomRepository: {
    findOne: jest.Mock;
  };
  let merchantRepository: {
    findOne: jest.Mock;
  };

  const mockHotel: Partial<Merchant> = {
    id: 'hotel-1',
    name: 'Grand Hotel',
    merchantType: MerchantType.HOTEL,
    isActive: true,
  };

  const mockRoom: Partial<HotelRoom> = {
    id: 'room-1',
    merchantId: 'hotel-1',
    name: 'Deluxe Suite',
    roomType: RoomType.SUITE,
    bedType: BedType.KING,
    basePrice: 150,
    maxOccupancy: 2,
    isAvailable: true,
  };

  const mockBooking: Partial<HotelBooking> = {
    id: 'booking-1',
    customerId: 'user-1',
    hotelId: 'hotel-1',
    roomId: 'room-1',
    status: BookingStatus.CONFIRMED,
    checkInDate: '2026-08-01',
    checkOutDate: '2026-08-05',
    guests: { adults: 2, children: 0 },
    totalNights: 4,
    pricePerNight: 150,
    totalAmount: 600,
    paymentMethod: 'credit_card',
    paymentStatus: PaymentStatus.PAID,
    confirmedAt: new Date(),
  };

  const createBookingDto: CreateBookingDto = {
    hotelId: 'hotel-1',
    roomId: 'room-1',
    checkInDate: '2026-08-10',
    checkOutDate: '2026-08-15',
    guests: { adults: 2, children: 0 },
    paymentMethod: 'credit_card',
  };

  beforeEach(async () => {
    const mockQb = {
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      skip: jest.fn().mockReturnThis(),
      take: jest.fn().mockReturnThis(),
      getCount: jest.fn().mockResolvedValue(0),
      getMany: jest.fn().mockResolvedValue([]),
      orderBy: jest.fn().mockReturnThis(),
    };

    bookingRepository = {
      find: jest.fn(),
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(mockQb),
    };

    roomRepository = {
      findOne: jest.fn(),
    };

    merchantRepository = {
      findOne: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        BookingService,
        {
          provide: getRepositoryToken(HotelBooking),
          useValue: bookingRepository,
        },
        {
          provide: getRepositoryToken(HotelRoom),
          useValue: roomRepository,
        },
        {
          provide: getRepositoryToken(Merchant),
          useValue: merchantRepository,
        },
      ],
    }).compile();

    service = module.get<BookingService>(BookingService);
  });

  describe('createBooking', () => {
    beforeEach(() => {
      merchantRepository.findOne.mockResolvedValue(mockHotel);
      roomRepository.findOne.mockResolvedValue(mockRoom);
      bookingRepository.create.mockImplementation((data) => data);
      bookingRepository.save.mockImplementation((data) =>
        Promise.resolve({ ...data, id: 'booking-new' }),
      );
    });

    it('should create a booking successfully', async () => {
      const result = await service.createBooking('user-1', createBookingDto);

      expect(result.id).toBe('booking-new');
      expect(result.customerId).toBe('user-1');
      expect(result.hotelId).toBe('hotel-1');
      expect(result.roomId).toBe('room-1');
      expect(result.status).toBe(BookingStatus.CONFIRMED);
      expect(result.totalNights).toBe(5);
      expect(result.totalAmount).toBe(750);
      expect(result.paymentStatus).toBe(PaymentStatus.PAID);
    });

    it('should throw NotFoundException when hotel not found', async () => {
      merchantRepository.findOne.mockResolvedValue(null);

      await expect(
        service.createBooking('user-1', createBookingDto),
      ).rejects.toThrow(NotFoundException);
    });

    it('should throw NotFoundException when room not found', async () => {
      roomRepository.findOne.mockResolvedValue(null);

      await expect(
        service.createBooking('user-1', createBookingDto),
      ).rejects.toThrow(NotFoundException);
    });

    it('should throw BadRequestException when check-out is before check-in', async () => {
      const invalidDto = {
        ...createBookingDto,
        checkInDate: '2026-08-15',
        checkOutDate: '2026-08-10',
      };

      await expect(
        service.createBooking('user-1', invalidDto),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw BadRequestException when check-in is in the past', async () => {
      const pastDto = {
        ...createBookingDto,
        checkInDate: '2020-01-01',
        checkOutDate: '2020-01-05',
      };

      await expect(
        service.createBooking('user-1', pastDto),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw BadRequestException when guests exceed room capacity', async () => {
      const overCapacityDto = {
        ...createBookingDto,
        guests: { adults: 5, children: 0 },
      };

      await expect(
        service.createBooking('user-1', overCapacityDto),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw BadRequestException on double-booking', async () => {
      const overlapQb = {
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        getCount: jest.fn().mockResolvedValue(1),
      };
      bookingRepository.createQueryBuilder.mockReturnValue(overlapQb);

      await expect(
        service.createBooking('user-1', createBookingDto),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('getBooking', () => {
    it('should return booking by id', async () => {
      bookingRepository.findOne.mockResolvedValue(mockBooking);

      const result = await service.getBooking('booking-1');

      expect(result).toEqual(mockBooking);
    });

    it('should throw NotFoundException when booking not found', async () => {
      bookingRepository.findOne.mockResolvedValue(null);

      await expect(service.getBooking('non-existent')).rejects.toThrow(
        NotFoundException,
      );
    });
  });

  describe('cancelBooking', () => {
    it('should cancel a booking', async () => {
      bookingRepository.findOne.mockResolvedValue(mockBooking);
      bookingRepository.save.mockImplementation((data) => Promise.resolve(data));

      const result = await service.cancelBooking('booking-1', 'user-1');

      expect(result.status).toBe(BookingStatus.CANCELLED);
      expect(result.cancelledAt).toBeDefined();
    });

    it('should throw ForbiddenException when user is not the booking owner', async () => {
      bookingRepository.findOne.mockResolvedValue(mockBooking);

      await expect(
        service.cancelBooking('booking-1', 'other-user'),
      ).rejects.toThrow(ForbiddenException);
    });

    it('should throw BadRequestException when booking is already cancelled', async () => {
      const cancelledBooking = { ...mockBooking, status: BookingStatus.CANCELLED };
      bookingRepository.findOne.mockResolvedValue(cancelledBooking);

      await expect(
        service.cancelBooking('booking-1', 'user-1'),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw BadRequestException when booking is already checked out', async () => {
      const completedBooking = { ...mockBooking, status: BookingStatus.CHECKED_OUT };
      bookingRepository.findOne.mockResolvedValue(completedBooking);

      await expect(
        service.cancelBooking('booking-1', 'user-1'),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('checkIn', () => {
    it('should check in a confirmed booking', async () => {
      bookingRepository.findOne.mockResolvedValue(mockBooking);
      bookingRepository.save.mockImplementation((data) => Promise.resolve(data));

      const result = await service.checkIn('booking-1');

      expect(result.status).toBe(BookingStatus.CHECKED_IN);
      expect(result.checkedInAt).toBeDefined();
    });

    it('should throw BadRequestException when booking is not confirmed', async () => {
      const pendingBooking = { ...mockBooking, status: BookingStatus.PENDING };
      bookingRepository.findOne.mockResolvedValue(pendingBooking);

      await expect(service.checkIn('booking-1')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('checkOut', () => {
    it('should check out a checked-in booking', async () => {
      const checkedInBooking = { ...mockBooking, status: BookingStatus.CHECKED_IN };
      bookingRepository.findOne.mockResolvedValue(checkedInBooking);
      bookingRepository.save.mockImplementation((data) => Promise.resolve(data));

      const result = await service.checkOut('booking-1');

      expect(result.status).toBe(BookingStatus.CHECKED_OUT);
      expect(result.checkedOutAt).toBeDefined();
    });

    it('should throw BadRequestException when booking is not checked in', async () => {
      bookingRepository.findOne.mockResolvedValue(mockBooking);

      await expect(service.checkOut('booking-1')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('getHistory', () => {
    it('should return booking history', async () => {
      const result = await service.getHistory('user-1', { page: 1, limit: 10 });

      expect(result.bookings).toBeDefined();
      expect(result.total).toBeDefined();
      expect(result.page).toBe(1);
      expect(result.limit).toBe(10);
    });

    it('should filter by status', async () => {
      const result = await service.getHistory('user-1', {
        status: BookingStatus.CONFIRMED,
        page: 1,
        limit: 10,
      });

      expect(result.bookings).toBeDefined();
    });
  });

  describe('modifyBooking', () => {
    it('should modify booking dates', async () => {
      bookingRepository.findOne.mockResolvedValue(mockBooking);
      bookingRepository.save.mockImplementation((data) => Promise.resolve(data));

      const result = await service.modifyBooking('booking-1', {
        checkInDate: '2026-08-02',
        checkOutDate: '2026-08-06',
      });

      expect(result.checkInDate).toBe('2026-08-02');
      expect(result.checkOutDate).toBe('2026-08-06');
      expect(result.totalNights).toBe(4);
    });

    it('should throw BadRequestException when modifying cancelled booking', async () => {
      const cancelledBooking = { ...mockBooking, status: BookingStatus.CANCELLED };
      bookingRepository.findOne.mockResolvedValue(cancelledBooking);

      await expect(
        service.modifyBooking('booking-1', { checkInDate: '2026-08-02' }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw BadRequestException when modifying completed booking', async () => {
      const completedBooking = { ...mockBooking, status: BookingStatus.CHECKED_OUT };
      bookingRepository.findOne.mockResolvedValue(completedBooking);

      await expect(
        service.modifyBooking('booking-1', { checkInDate: '2026-08-02' }),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
