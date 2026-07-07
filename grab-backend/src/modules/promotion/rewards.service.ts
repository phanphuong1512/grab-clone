import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { RewardsPoint, RewardPointType } from '../../database/entities/rewards-point.entity';

@Injectable()
export class RewardsService {
  constructor(
    @InjectRepository(RewardsPoint)
    private readonly rewardsPointRepository: Repository<RewardsPoint>,
  ) {}

  async getPoints(userId: string): Promise<{ total: number; history: RewardsPoint[] }> {
    const history = await this.rewardsPointRepository.find({
      where: { userId },
      order: { createdAt: 'DESC' },
    });

    const total = history.reduce((sum, entry) => {
      switch (entry.type) {
        case RewardPointType.EARN:
          return sum + entry.points;
        case RewardPointType.REDEEM:
        case RewardPointType.EXPIRE:
          return sum - entry.points;
        default:
          return sum;
      }
    }, 0);

    return { total: Math.max(total, 0), history };
  }

  async earnPoints(
    userId: string,
    points: number,
    referenceId: string,
    referenceType: string,
    expiresAt?: Date,
  ): Promise<RewardsPoint> {
    const entry = this.rewardsPointRepository.create({
      userId,
      points,
      type: RewardPointType.EARN,
      referenceId,
      referenceType,
      expiresAt,
    });

    return this.rewardsPointRepository.save(entry);
  }

  async redeemPoints(
    userId: string,
    points: number,
    referenceId: string,
  ): Promise<RewardsPoint> {
    const { total } = await this.getPoints(userId);

    if (total < points) {
      throw new Error('Insufficient reward points');
    }

    const entry = this.rewardsPointRepository.create({
      userId,
      points,
      type: RewardPointType.REDEEM,
      referenceId,
      referenceType: 'redemption',
    });

    return this.rewardsPointRepository.save(entry);
  }
}
