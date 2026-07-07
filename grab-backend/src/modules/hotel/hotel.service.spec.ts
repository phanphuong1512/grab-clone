import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException } from '@nestjs/common';
import { HotelService } from './hotel.service';
import { Merchant, MerchantType } from '../../database/entities/merchant.entity';
import { HotelRoom } from '../../database/entities/hotel-room.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';

describe('HotelService', () => {
  let service: HotelService;
  let merchantRepository: {
    findOne: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let roomRepository: {
    find: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let bookingRepository: {
    createQueryBuilder: jest.Mock;
  };

  const mockHotel: Partial<Merchant> = {
    id: 'hotel-1',
    name: 'Grand Hotel',
    merchantType: MerchantType.HOTEL,
    isActive: true,
    rating: 4.5,
    address: '123 Main St',
  };

  const mockRooms: Partial<HotelRoom>[] = [
    {
      id: 'room-1',
      merchantId: 'hotel-1',
      name: 'Deluxe Suite',
      basePrice: 150,
      maxOccupancy: 2,
      isAvailable: true,
    },
    {
      id: 'room-2',
      merchantId: 'hotel-1',
      name: 'Family Room',
      basePrice: 250,
      maxOccupancy: 4,
      isAvailable: true,
    },
  ];

  beforeEach(async () => {
    const mockQb = {
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      skip: jest.fn().mockReturnThis(),
      take: jest.fn().mockReturnThis(),
      getCount: jest.fn().mockResolvedValue(1),
      getMany: jest.fn().mockResolvedValue([mockHotel]),
      select: jest.fn().mockReturnThis(),
      getQuery: jest.fn().mockReturnValue('SELECT ...'),
      getParameters: jest.fn().mockReturnValue({}),
      setParameters: jest.fn().mockReturnThis(),
    };

    merchantRepository = {
      findOne: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(mockQb),
    };

    roomRepository = {
      find: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue({
        ...mockQb,
        getMany: jest.fn().mockResolvedValue(mockRooms),
      }),
    };

    bookingRepository = {
      createQueryBuilder: jest.fn().mockReturnValue({
        ...mockQb,
        getMany: jest.fn().mockResolvedValue([]),
      }),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        HotelService,
        {
          provide: getRepositoryToken(Merchant),
          useValue: merchantRepository,
        },
        {
          provide: getRepositoryToken(HotelRoom),
          useValue: roomRepository,
        },
        {
          provide: getRepositoryToken(HotelBooking),
          useValue: bookingRepository,
        },
      ],
    }).compile();

    service = module.get<HotelService>(HotelService);
  });

  describe('searchHotels', () => {
    it('should return hotels matching search criteria', async () => {
      const filters = {
        page: 1,
        limit: 10,
      };

      const result = await service.searchHotels(filters);

      expect(result.hotels).toEqual([mockHotel]);
      expect(result.total).toBe(1);
      expect(result.page).toBe(1);
      expect(result.limit).toBe(10);
    });

    it('should apply price filters when provided', async () => {
      const filters = {
        priceMin: 100,
        priceMax: 300,
        page: 1,
        limit: 10,
      };

      const result = await service.searchHotels(filters);

      expect(result.hotels).toBeDefined();
      expect(merchantRepository.createQueryBuilder).toHaveBeenCalled();
    });

    it('should apply rating filter when provided', async () => {
      const filters = {
        rating: 4,
        page: 1,
        limit: 10,
      };

      const result = await service.searchHotels(filters);

      expect(result.hotels).toBeDefined();
    });
  });

  describe('getHotel', () => {
    it('should return hotel by id', async () => {
      merchantRepository.findOne.mockResolvedValue(mockHotel);

      const result = await service.getHotel('hotel-1');

      expect(result).toEqual(mockHotel);
      expect(merchantRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'hotel-1', merchantType: MerchantType.HOTEL, isActive: true },
      });
    });

    it('should throw NotFoundException when hotel not found', async () => {
      merchantRepository.findOne.mockResolvedValue(null);

      await expect(service.getHotel('non-existent')).rejects.toThrow(NotFoundException);
    });
  });

  describe('getAvailableRooms', () => {
    it('should return available rooms for given dates', async () => {
      merchantRepository.findOne.mockResolvedValue(mockHotel);

      const result = await service.getAvailableRooms(
        'hotel-1',
        '2026-08-01',
        '2026-08-05',
      );

      expect(result).toEqual(mockRooms);
    });

    it('should filter by guest count when provided', async () => {
      merchantRepository.findOne.mockResolvedValue(mockHotel);

      const result = await service.getAvailableRooms(
        'hotel-1',
        '2026-08-01',
        '2026-08-05',
        3,
      );

      expect(result).toBeDefined();
    });

    it('should throw NotFoundException when hotel not found', async () => {
      merchantRepository.findOne.mockResolvedValue(null);

      await expect(
        service.getAvailableRooms('non-existent', '2026-08-01', '2026-08-05'),
      ).rejects.toThrow(NotFoundException);
    });
  });
});
