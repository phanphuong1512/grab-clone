import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ConflictException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, Repository } from 'typeorm';
import { Wallet } from '../../database/entities/wallet.entity';
import { WalletTransaction } from '../../database/entities/wallet-transaction.entity';
import {
  WalletTransactionType,
  TransactionStatus,
} from './enums';
import { TransactionFilterDto } from './dto/transaction-filter.dto';

const DEFAULT_CURRENCY = 'VND';
const MIN_TRANSFER_AMOUNT = 1000;

@Injectable()
export class WalletService {
  constructor(
    @InjectRepository(Wallet)
    private readonly walletRepository: Repository<Wallet>,
    @InjectRepository(WalletTransaction)
    private readonly transactionRepository: Repository<WalletTransaction>,
    private readonly dataSource: DataSource,
  ) {}

  async getBalance(userId: string): Promise<Wallet> {
    const wallet = await this.walletRepository.findOne({ where: { userId } });
    if (!wallet) {
      throw new NotFoundException('Wallet not found');
    }
    return wallet;
  }

  async topUp(
    userId: string,
    amount: number,
    currency: string = DEFAULT_CURRENCY,
    referenceId?: string,
  ): Promise<{ wallet: Wallet; transaction: WalletTransaction }> {
    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      const wallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      if (!wallet.isActive) {
        throw new BadRequestException('Wallet is deactivated');
      }

      const newBalance = Number(wallet.balance) + amount;

      const updatedWallet = { ...wallet, balance: newBalance };
      await queryRunner.manager.save(Wallet, updatedWallet);

      const transaction = queryRunner.manager.create(WalletTransaction, {
        walletId: wallet.id,
        type: WalletTransactionType.TOPUP,
        amount,
        balanceAfter: newBalance,
        referenceId,
        referenceType: 'topup',
        description: `Top up ${amount} ${currency}`,
        status: TransactionStatus.COMPLETED,
      });
      const savedTransaction = await queryRunner.manager.save(
        WalletTransaction,
        transaction,
      );

      await queryRunner.commitTransaction();

      return { wallet: updatedWallet, transaction: savedTransaction };
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async transfer(
    fromUserId: string,
    toUserId: string,
    amount: number,
    description?: string,
  ): Promise<{ fromTransaction: WalletTransaction; toTransaction: WalletTransaction }> {
    if (fromUserId === toUserId) {
      throw new BadRequestException('Cannot transfer to the same wallet');
    }

    if (amount < MIN_TRANSFER_AMOUNT) {
      throw new BadRequestException(
        `Minimum transfer amount is ${MIN_TRANSFER_AMOUNT}`,
      );
    }

    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      const fromWallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId: fromUserId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!fromWallet) {
        throw new NotFoundException('Sender wallet not found');
      }

      if (!fromWallet.isActive) {
        throw new BadRequestException('Sender wallet is deactivated');
      }

      if (Number(fromWallet.balance) < amount) {
        throw new BadRequestException('Insufficient balance');
      }

      const toWallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId: toUserId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!toWallet) {
        throw new NotFoundException('Recipient wallet not found');
      }

      if (!toWallet.isActive) {
        throw new BadRequestException('Recipient wallet is deactivated');
      }

      const newFromBalance = Number(fromWallet.balance) - amount;
      const newToBalance = Number(toWallet.balance) + amount;

      const updatedFromWallet = { ...fromWallet, balance: newFromBalance };
      const updatedToWallet = { ...toWallet, balance: newToBalance };
      await queryRunner.manager.save(Wallet, [
        updatedFromWallet,
        updatedToWallet,
      ]);

      const fromTransaction = queryRunner.manager.create(WalletTransaction, {
        walletId: fromWallet.id,
        type: WalletTransactionType.TRANSFER_OUT,
        amount,
        balanceAfter: newFromBalance,
        referenceId: toUserId,
        referenceType: 'transfer',
        description: description ?? `Transfer to ${toUserId}`,
        status: TransactionStatus.COMPLETED,
      });

      const toTransaction = queryRunner.manager.create(WalletTransaction, {
        walletId: toWallet.id,
        type: WalletTransactionType.TRANSFER_IN,
        amount,
        balanceAfter: newToBalance,
        referenceId: fromUserId,
        referenceType: 'transfer',
        description: description ?? `Transfer from ${fromUserId}`,
        status: TransactionStatus.COMPLETED,
      });

      const savedFrom = await queryRunner.manager.save(
        WalletTransaction,
        fromTransaction,
      );
      const savedTo = await queryRunner.manager.save(
        WalletTransaction,
        toTransaction,
      );

      await queryRunner.commitTransaction();

      return { fromTransaction: savedFrom, toTransaction: savedTo };
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async processPayment(
    userId: string,
    amount: number,
    referenceId: string,
    referenceType: string,
    description?: string,
  ): Promise<{ wallet: Wallet; transaction: WalletTransaction }> {
    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      const wallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      if (!wallet.isActive) {
        throw new BadRequestException('Wallet is deactivated');
      }

      if (Number(wallet.balance) < amount) {
        throw new BadRequestException('Insufficient balance');
      }

      const newBalance = Number(wallet.balance) - amount;
      const updatedWallet = { ...wallet, balance: newBalance };
      await queryRunner.manager.save(Wallet, updatedWallet);

      const transaction = queryRunner.manager.create(WalletTransaction, {
        walletId: wallet.id,
        type: WalletTransactionType.PAYMENT,
        amount,
        balanceAfter: newBalance,
        referenceId,
        referenceType,
        description: description ?? `Payment for ${referenceType} ${referenceId}`,
        status: TransactionStatus.COMPLETED,
      });
      const savedTransaction = await queryRunner.manager.save(
        WalletTransaction,
        transaction,
      );

      await queryRunner.commitTransaction();

      return { wallet: updatedWallet, transaction: savedTransaction };
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async refund(
    userId: string,
    amount: number,
    referenceId: string,
    referenceType: string,
    description?: string,
  ): Promise<{ wallet: Wallet; transaction: WalletTransaction }> {
    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      const wallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      const newBalance = Number(wallet.balance) + amount;
      const updatedWallet = { ...wallet, balance: newBalance };
      await queryRunner.manager.save(Wallet, updatedWallet);

      const transaction = queryRunner.manager.create(WalletTransaction, {
        walletId: wallet.id,
        type: WalletTransactionType.REFUND,
        amount,
        balanceAfter: newBalance,
        referenceId,
        referenceType,
        description: description ?? `Refund for ${referenceType} ${referenceId}`,
        status: TransactionStatus.COMPLETED,
      });
      const savedTransaction = await queryRunner.manager.save(
        WalletTransaction,
        transaction,
      );

      await queryRunner.commitTransaction();

      return { wallet: updatedWallet, transaction: savedTransaction };
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async getTransactions(
    userId: string,
    filters: TransactionFilterDto,
  ): Promise<{ transactions: WalletTransaction[]; total: number }> {
    const wallet = await this.walletRepository.findOne({ where: { userId } });
    if (!wallet) {
      throw new NotFoundException('Wallet not found');
    }

    const { page, limit, type, status } = filters;
    const skip = (page - 1) * limit;

    const where: Record<string, unknown> = { walletId: wallet.id };
    if (type) {
      where.type = type;
    }
    if (status) {
      where.status = status;
    }

    const [transactions, total] = await this.transactionRepository.findAndCount(
      {
        where,
        order: { createdAt: 'DESC' },
        skip,
        take: limit,
      },
    );

    return { transactions, total };
  }

  async createWallet(userId: string): Promise<Wallet> {
    const existing = await this.walletRepository.findOne({
      where: { userId },
    });
    if (existing) {
      throw new ConflictException('Wallet already exists for this user');
    }

    const wallet = this.walletRepository.create({
      userId,
      balance: 0,
      currency: DEFAULT_CURRENCY,
      isActive: true,
    });

    return this.walletRepository.save(wallet);
  }
}
