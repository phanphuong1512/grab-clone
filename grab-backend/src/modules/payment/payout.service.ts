import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Payout } from '../../database/entities/payout.entity';
import { RecipientType, PayoutStatus } from './enums';

@Injectable()
export class PayoutService {
  constructor(
    @InjectRepository(Payout)
    private readonly payoutRepository: Repository<Payout>,
  ) {}

  async calculatePayout(
    recipientId: string,
    recipientType: RecipientType,
    startDate: string,
    endDate: string,
  ): Promise<Payout> {
    if (new Date(startDate) >= new Date(endDate)) {
      throw new BadRequestException('Start date must be before end date');
    }

    const existing = await this.payoutRepository
      .createQueryBuilder('payout')
      .where('payout.recipientId = :recipientId', { recipientId })
      .andWhere('payout.recipientType = :recipientType', { recipientType })
      .andWhere("payout.period->>'startDate' = :startDate", { startDate })
      .andWhere("payout.period->>'endDate' = :endDate", { endDate })
      .getOne();

    if (existing) {
      throw new BadRequestException(
        'Payout already calculated for this period',
      );
    }

    // In production, this would query completed payments/orders
    // for the recipient within the date range to calculate earnings.
    // For now, we create the payout record with amount 0
    // and expect it to be populated by an external earnings calculation.
    const payout = this.payoutRepository.create({
      recipientId,
      recipientType,
      amount: 0,
      status: PayoutStatus.PENDING,
      period: { startDate, endDate },
    });

    return this.payoutRepository.save(payout);
  }

  async batchProcess(): Promise<{ processed: number; failed: number }> {
    const pendingPayouts = await this.payoutRepository.find({
      where: { status: PayoutStatus.PENDING },
    });

    let processed = 0;
    let failed = 0;

    for (const payout of pendingPayouts) {
      try {
        const updatedPayout = {
          ...payout,
          status: PayoutStatus.PROCESSING,
        };
        await this.payoutRepository.save(updatedPayout);

        // In production, this would initiate the actual bank transfer.
        // Mark as completed for now.
        const completedPayout = {
          ...updatedPayout,
          status: PayoutStatus.COMPLETED,
          processedAt: new Date(),
        };
        await this.payoutRepository.save(completedPayout);
        processed++;
      } catch {
        const failedPayout = {
          ...payout,
          status: PayoutStatus.FAILED,
        };
        await this.payoutRepository.save(failedPayout);
        failed++;
      }
    }

    return { processed, failed };
  }

  async getPayoutHistory(recipientId: string): Promise<Payout[]> {
    return this.payoutRepository.find({
      where: { recipientId },
      order: { createdAt: 'DESC' },
    });
  }

  async getById(payoutId: string): Promise<Payout> {
    const payout = await this.payoutRepository.findOne({
      where: { id: payoutId },
    });

    if (!payout) {
      throw new NotFoundException('Payout not found');
    }

    return payout;
  }
}
