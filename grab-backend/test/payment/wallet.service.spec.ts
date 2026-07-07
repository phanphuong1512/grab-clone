import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, BadRequestException, ConflictException } from '@nestjs/common';
import { DataSource, Repository } from 'typeorm';
import { WalletService } from '../../src/modules/payment/wallet.service';
import { Wallet } from '../../src/database/entities/wallet.entity';
import { WalletTransaction } from '../../src/database/entities/wallet-transaction.entity';
import {
  WalletTransactionType,
  TransactionStatus,
} from '../../src/modules/payment/enums';

describe('WalletService', () => {
  let service: WalletService;
  let walletRepository: {
    findOne: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
  };
  let transactionRepository: {
    findAndCount: jest.Mock;
    create: jest.Mock;
    save: jest.Mock;
  };
  let mockQueryRunner: {
    connect: jest.Mock;
    startTransaction: jest.Mock;
    commitTransaction: jest.Mock;
    rollbackTransaction: jest.Mock;
    release: jest.Mock;
    manager: {
      findOne: jest.Mock;
      save: jest.Mock;
      create: jest.Mock;
    };
  };
  let dataSource: { createQueryRunner: jest.Mock };

  const WALLET_ID = 'wallet-1';
  const USER_ID = 'user-1';
  const OTHER_USER_ID = 'user-2';
  const OTHER_WALLET_ID = 'wallet-2';

  beforeEach(async () => {
    mockQueryRunner = {
      connect: jest.fn(),
      startTransaction: jest.fn(),
      commitTransaction: jest.fn(),
      rollbackTransaction: jest.fn(),
      release: jest.fn(),
      manager: {
        findOne: jest.fn(),
        save: jest.fn(),
        create: jest.fn(),
      },
    };

    dataSource = {
      createQueryRunner: jest.fn().mockReturnValue(mockQueryRunner),
    };

    walletRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };

    transactionRepository = {
      findAndCount: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        WalletService,
        {
          provide: getRepositoryToken(Wallet),
          useValue: walletRepository,
        },
        {
          provide: getRepositoryToken(WalletTransaction),
          useValue: transactionRepository,
        },
        {
          provide: DataSource,
          useValue: dataSource,
        },
      ],
    }).compile();

    service = module.get<WalletService>(WalletService);
  });

  describe('getBalance', () => {
    it('should return wallet balance', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 100000,
        currency: 'VND',
        isActive: true,
      };

      walletRepository.findOne.mockResolvedValue(wallet);

      const result = await service.getBalance(USER_ID);

      expect(result).toEqual(wallet);
      expect(walletRepository.findOne).toHaveBeenCalledWith({
        where: { userId: USER_ID },
      });
    });

    it('should throw NotFoundException if wallet not found', async () => {
      walletRepository.findOne.mockResolvedValue(null);

      await expect(service.getBalance('unknown')).rejects.toThrow(
        NotFoundException,
      );
    });
  });

  describe('topUp', () => {
    it('should add funds to wallet successfully', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 50000,
        currency: 'VND',
        isActive: true,
        version: 1,
      };
      const transaction = {
        id: 'txn-1',
        walletId: WALLET_ID,
        type: WalletTransactionType.TOPUP,
        amount: 100000,
        balanceAfter: 150000,
        status: TransactionStatus.COMPLETED,
      };

      mockQueryRunner.manager.findOne.mockResolvedValue(wallet);
      mockQueryRunner.manager.save.mockResolvedValueOnce({
        ...wallet,
        balance: 150000,
      });
      mockQueryRunner.manager.create.mockReturnValue(transaction);
      mockQueryRunner.manager.save.mockResolvedValueOnce(transaction);

      const result = await service.topUp(USER_ID, 100000);

      expect(result.wallet.balance).toBe(150000);
      expect(result.transaction).toEqual(transaction);
      expect(mockQueryRunner.commitTransaction).toHaveBeenCalled();
      expect(mockQueryRunner.release).toHaveBeenCalled();
    });

    it('should throw NotFoundException if wallet not found', async () => {
      mockQueryRunner.manager.findOne.mockResolvedValue(null);

      await expect(service.topUp('unknown', 100000)).rejects.toThrow(
        NotFoundException,
      );
      expect(mockQueryRunner.rollbackTransaction).toHaveBeenCalled();
    });

    it('should throw BadRequestException if wallet is deactivated', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 50000,
        isActive: false,
      };

      mockQueryRunner.manager.findOne.mockResolvedValue(wallet);

      await expect(service.topUp(USER_ID, 100000)).rejects.toThrow(
        BadRequestException,
      );
      expect(mockQueryRunner.rollbackTransaction).toHaveBeenCalled();
    });
  });

  describe('transfer', () => {
    it('should transfer funds between wallets', async () => {
      const fromWallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 200000,
        isActive: true,
      };
      const toWallet = {
        id: OTHER_WALLET_ID,
        userId: OTHER_USER_ID,
        balance: 50000,
        isActive: true,
      };

      mockQueryRunner.manager.findOne
        .mockResolvedValueOnce(fromWallet)
        .mockResolvedValueOnce(toWallet);
      mockQueryRunner.manager.save.mockResolvedValue([]);
      mockQueryRunner.manager.create.mockReturnValue({});

      const result = await service.transfer(USER_ID, OTHER_USER_ID, 100000);

      expect(mockQueryRunner.manager.save).toHaveBeenCalled();
      expect(mockQueryRunner.commitTransaction).toHaveBeenCalled();
    });

    it('should throw if transferring to self', async () => {
      await expect(
        service.transfer(USER_ID, USER_ID, 100000),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if amount is below minimum', async () => {
      await expect(
        service.transfer(USER_ID, OTHER_USER_ID, 500),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if insufficient balance', async () => {
      const fromWallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 50000,
        isActive: true,
      };
      const toWallet = {
        id: OTHER_WALLET_ID,
        userId: OTHER_USER_ID,
        balance: 0,
        isActive: true,
      };

      mockQueryRunner.manager.findOne
        .mockResolvedValueOnce(fromWallet)
        .mockResolvedValueOnce(toWallet);

      await expect(
        service.transfer(USER_ID, OTHER_USER_ID, 100000),
      ).rejects.toThrow(BadRequestException);
      expect(mockQueryRunner.rollbackTransaction).toHaveBeenCalled();
    });

    it('should throw if sender wallet is deactivated', async () => {
      const fromWallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 200000,
        isActive: false,
      };

      mockQueryRunner.manager.findOne.mockResolvedValueOnce(fromWallet);

      await expect(
        service.transfer(USER_ID, OTHER_USER_ID, 100000),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if recipient wallet not found', async () => {
      const fromWallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 200000,
        isActive: true,
      };

      mockQueryRunner.manager.findOne
        .mockResolvedValueOnce(fromWallet)
        .mockResolvedValueOnce(null);

      await expect(
        service.transfer(USER_ID, 'unknown', 100000),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('processPayment', () => {
    it('should deduct funds from wallet for payment', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 200000,
        isActive: true,
      };
      const transaction = {
        id: 'txn-pay',
        walletId: WALLET_ID,
        type: WalletTransactionType.PAYMENT,
        amount: 75000,
        balanceAfter: 125000,
        status: TransactionStatus.COMPLETED,
      };

      mockQueryRunner.manager.findOne.mockResolvedValue(wallet);
      mockQueryRunner.manager.save.mockResolvedValueOnce({
        ...wallet,
        balance: 125000,
      });
      mockQueryRunner.manager.create.mockReturnValue(transaction);
      mockQueryRunner.manager.save.mockResolvedValueOnce(transaction);

      const result = await service.processPayment(
        USER_ID,
        75000,
        'order-1',
        'ride',
      );

      expect(result.wallet.balance).toBe(125000);
      expect(mockQueryRunner.commitTransaction).toHaveBeenCalled();
    });

    it('should throw if insufficient balance for payment', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 10000,
        isActive: true,
      };

      mockQueryRunner.manager.findOne.mockResolvedValue(wallet);

      await expect(
        service.processPayment(USER_ID, 75000, 'order-1', 'ride'),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw if wallet is deactivated', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 200000,
        isActive: false,
      };

      mockQueryRunner.manager.findOne.mockResolvedValue(wallet);

      await expect(
        service.processPayment(USER_ID, 75000, 'order-1', 'ride'),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('refund', () => {
    it('should add refund amount to wallet', async () => {
      const wallet = {
        id: WALLET_ID,
        userId: USER_ID,
        balance: 50000,
        isActive: true,
      };
      const transaction = {
        id: 'txn-refund',
        walletId: WALLET_ID,
        type: WalletTransactionType.REFUND,
        amount: 75000,
        balanceAfter: 125000,
        status: TransactionStatus.COMPLETED,
      };

      mockQueryRunner.manager.findOne.mockResolvedValue(wallet);
      mockQueryRunner.manager.save.mockResolvedValueOnce({
        ...wallet,
        balance: 125000,
      });
      mockQueryRunner.manager.create.mockReturnValue(transaction);
      mockQueryRunner.manager.save.mockResolvedValueOnce(transaction);

      const result = await service.refund(
        USER_ID,
        75000,
        'order-1',
        'ride',
      );

      expect(result.wallet.balance).toBe(125000);
      expect(mockQueryRunner.commitTransaction).toHaveBeenCalled();
    });
  });

  describe('createWallet', () => {
    it('should create a new wallet', async () => {
      const newWallet = {
        id: 'new-wallet',
        userId: 'new-user',
        balance: 0,
        currency: 'VND',
        isActive: true,
      };

      walletRepository.findOne.mockResolvedValue(null);
      walletRepository.create.mockReturnValue(newWallet);
      walletRepository.save.mockResolvedValue(newWallet);

      const result = await service.createWallet('new-user');

      expect(result).toEqual(newWallet);
    });

    it('should throw if wallet already exists', async () => {
      walletRepository.findOne.mockResolvedValue({ id: 'existing' });

      await expect(service.createWallet(USER_ID)).rejects.toThrow(
        ConflictException,
      );
    });
  });

  describe('getTransactions', () => {
    it('should return filtered transactions', async () => {
      const wallet = { id: WALLET_ID, userId: USER_ID };
      const transactions = [
        {
          id: 'txn-1',
          walletId: WALLET_ID,
          type: WalletTransactionType.TOPUP,
          amount: 100000,
        },
      ];

      walletRepository.findOne.mockResolvedValue(wallet);
      transactionRepository.findAndCount.mockResolvedValue([
        transactions,
        1,
      ]);

      const result = await service.getTransactions(USER_ID, {
        page: 1,
        limit: 20,
      } as any);

      expect(result.transactions).toEqual(transactions);
      expect(result.total).toBe(1);
    });

    it('should throw if wallet not found', async () => {
      walletRepository.findOne.mockResolvedValue(null);

      await expect(
        service.getTransactions('unknown', { page: 1, limit: 20 } as any),
      ).rejects.toThrow(NotFoundException);
    });
  });
});
