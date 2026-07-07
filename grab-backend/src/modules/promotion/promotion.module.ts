import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { PromotionController } from './promotion.controller';
import { PromotionService } from './promotion.service';
import { ReferralService } from './referral.service';
import { RewardsService } from './rewards.service';
import { Promotion } from '../../database/entities/promotion.entity';
import { PromoCode } from '../../database/entities/promo-code.entity';
import { Referral } from '../../database/entities/referral.entity';
import { RewardsPoint } from '../../database/entities/rewards-point.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Promotion, PromoCode, Referral, RewardsPoint])],
  controllers: [PromotionController],
  providers: [PromotionService, ReferralService, RewardsService],
  exports: [PromotionService, ReferralService, RewardsService],
})
export class PromotionModule {}
