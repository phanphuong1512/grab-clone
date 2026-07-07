import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException } from '@nestjs/common';
import { UserService } from './user.service';
import { User } from '../../database/entities/user.entity';
import { Address } from '../../database/entities/address.entity';

describe('UserService', () => {
  let service: UserService;
  let userRepository: { findOne: jest.Mock; save: jest.Mock };
  let addressRepository: { find: jest.Mock; findOne: jest.Mock; create: jest.Mock; save: jest.Mock; remove: jest.Mock };

  beforeEach(async () => {
    userRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
    };

    addressRepository = {
      find: jest.fn(),
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      remove: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UserService,
        {
          provide: getRepositoryToken(User),
          useValue: userRepository,
        },
        {
          provide: getRepositoryToken(Address),
          useValue: addressRepository,
        },
      ],
    }).compile();

    service = module.get<UserService>(UserService);
  });

  describe('getProfile', () => {
    it('should return user profile', async () => {
      const userId = '1';
      const user = { id: userId, fullName: 'Test User' };

      userRepository.findOne.mockResolvedValue(user);

      const result = await service.getProfile(userId);

      expect(result).toEqual(user);
    });

    it('should throw NotFoundException if user not found', async () => {
      userRepository.findOne.mockResolvedValue(null);

      await expect(service.getProfile('1')).rejects.toThrow(NotFoundException);
    });
  });

  describe('updateProfile', () => {
    it('should update user profile', async () => {
      const userId = '1';
      const user = { id: userId, fullName: 'Test User' };
      const updateDto = { fullName: 'Updated User' };

      userRepository.findOne.mockResolvedValue(user);
      userRepository.save.mockResolvedValue({ ...user, ...updateDto });

      const result = await service.updateProfile(userId, updateDto);

      expect(result.fullName).toBe('Updated User');
    });
  });

  describe('createAddress', () => {
    it('should create a new address', async () => {
      const userId = '1';
      const createDto = {
        label: 'Home',
        address: '123 Main St',
      };

      const address = { id: '1', userId, ...createDto };
      addressRepository.create.mockReturnValue(address);
      addressRepository.save.mockResolvedValue(address);

      const result = await service.createAddress(userId, createDto);

      expect(result).toEqual(address);
    });
  });

  describe('listAddresses', () => {
    it('should return list of addresses', async () => {
      const userId = '1';
      const addresses = [
        { id: '1', userId, label: 'Home' },
        { id: '2', userId, label: 'Work' },
      ];

      addressRepository.find.mockResolvedValue(addresses);

      const result = await service.listAddresses(userId);

      expect(result).toEqual(addresses);
    });
  });

  describe('updateAddress', () => {
    it('should update an address', async () => {
      const userId = '1';
      const addressId = '1';
      const address = { id: addressId, userId, label: 'Home' };
      const updateDto = { label: 'Updated Home' };

      addressRepository.findOne.mockResolvedValue(address);
      addressRepository.save.mockResolvedValue({ ...address, ...updateDto });

      const result = await service.updateAddress(userId, addressId, updateDto);

      expect(result.label).toBe('Updated Home');
    });

    it('should throw NotFoundException if address not found', async () => {
      addressRepository.findOne.mockResolvedValue(null);

      await expect(service.updateAddress('1', '1', {})).rejects.toThrow(NotFoundException);
    });
  });

  describe('deleteAddress', () => {
    it('should delete an address', async () => {
      const userId = '1';
      const addressId = '1';
      const address = { id: addressId, userId, label: 'Home' };

      addressRepository.findOne.mockResolvedValue(address);
      addressRepository.remove.mockResolvedValue(undefined);

      await service.deleteAddress(userId, addressId);

      expect(addressRepository.remove).toHaveBeenCalledWith(address);
    });

    it('should throw NotFoundException if address not found', async () => {
      addressRepository.findOne.mockResolvedValue(null);

      await expect(service.deleteAddress('1', '1')).rejects.toThrow(NotFoundException);
    });
  });
});
