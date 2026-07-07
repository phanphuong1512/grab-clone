import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Referral, ReferralStatus } from '../../database/entities/referral.entity';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class ReferralService {
  constructor(
    @InjectRepository(Referral)
    private readonly referralRepository: Repository<Referral>,
  ) {}

  async getReferral(userId: string): Promise<Referral | null> {
    const referral = await this.referralRepository.findOne({
      where: { referrerId: userId },
      order: { createdAt: 'DESC' },
    });

    return referral;
  }

  async createReferralCode(userId: string): Promise<Referral> {
    const existingReferral = await this.referralRepository.findOne({
      where: { referrerId: userId },
    });

    if (existingReferral) {
      return existingReferral;
    }

    const referral = this.referralRepository.create({
      referrerId: userId,
      referralCode: `REF-${uuidv4().substring(0, 8).toUpperCase()}`,
      status: ReferralStatus.PENDING,
    });

    return this.referralRepository.save(referral);
  }

  async claimReferral(
    userId: string,
    code: string,
  ): Promise<{ referrerReward: number; referredReward: number }> {
    const referral = await this.referralRepository.findOne({
      where: { referralCode: code },
    });

    if (!referral) {
      throw new NotFoundException('Invalid referral code');
    }

    if (referral.status !== ReferralStatus.PENDING) {
      throw new BadRequestException('Referral code already used');
    }

    if (referral.referrerId === userId) {
      throw new BadRequestException('Cannot use your own referral code');
    }

    const REFERRER_REWARD = 10.0;
    const REFERRED_REWARD = 5.0;

    const updatedReferral = {
      ...referral,
      referredId: userId,
      status: ReferralStatus.COMPLETED,
      rewardAmount: REFERRER_REWARD,
      completedAt: new Date(),
    };

    await this.referralRepository.save(updatedReferral);

    return {
      referrerReward: REFERRER_REWARD,
      referredReward: REFERRED_REWARD,
    };
  }
}
