import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, MoreThanOrEqual, LessThanOrEqual } from 'typeorm';
import { Promotion, PromotionType } from '../../database/entities/promotion.entity';
import { PromoCode } from '../../database/entities/promo-code.entity';

@Injectable()
export class PromotionService {
  constructor(
    @InjectRepository(Promotion)
    private readonly promotionRepository: Repository<Promotion>,
    @InjectRepository(PromoCode)
    private readonly promoCodeRepository: Repository<PromoCode>,
  ) {}

  async getActivePromotions(): Promise<Promotion[]> {
    const now = new Date();

    return this.promotionRepository.find({
      where: {
        isActive: true,
        startDate: LessThanOrEqual(now),
        endDate: MoreThanOrEqual(now),
      },
      order: { createdAt: 'DESC' },
    });
  }

  async validatePromoCode(code: string): Promise<{ valid: boolean; promotion?: Promotion; promoCode?: PromoCode }> {
    const promoCode = await this.promoCodeRepository.findOne({
      where: { code, isActive: true },
      relations: { promotion: true },
    });

    if (!promoCode) {
      return { valid: false };
    }

    const now = new Date();
    if (promoCode.expiresAt && promoCode.expiresAt < now) {
      return { valid: false };
    }

    if (promoCode.maxUses !== null && promoCode.maxUses !== undefined && promoCode.usedCount >= promoCode.maxUses) {
      return { valid: false };
    }

    const promotion = promoCode.promotion;
    if (!promotion.isActive || promotion.startDate > now || promotion.endDate < now) {
      return { valid: false };
    }

    if (promotion.usageLimit !== null && promotion.usageLimit !== undefined && promotion.usedCount >= promotion.usageLimit) {
      return { valid: false };
    }

    return { valid: true, promotion, promoCode };
  }

  async applyPromoCode(
    userId: string,
    code: string,
    orderAmount: number,
  ): Promise<{ discount: number; promoCodeId: string }> {
    const { valid, promotion, promoCode } = await this.validatePromoCode(code);

    if (!valid || !promotion || !promoCode) {
      throw new BadRequestException('Invalid or expired promo code');
    }

    if (promotion.minOrderAmount !== null && promotion.minOrderAmount !== undefined && orderAmount < promotion.minOrderAmount) {
      throw new BadRequestException(
        `Minimum order amount is ${promotion.minOrderAmount}`,
      );
    }

    let discount = 0;

    switch (promotion.type) {
      case PromotionType.PERCENTAGE:
        discount = (orderAmount * promotion.value) / 100;
        if (promotion.maxDiscount !== null && promotion.maxDiscount !== undefined) {
          discount = Math.min(discount, promotion.maxDiscount);
        }
        break;
      case PromotionType.FIXED:
        discount = promotion.value;
        break;
      case PromotionType.FREE_DELIVERY:
        discount = 0;
        break;
    }

    discount = Math.min(discount, orderAmount);

    const updatedPromoCode = { ...promoCode, usedCount: promoCode.usedCount + 1 };
    await this.promoCodeRepository.save(updatedPromoCode);

    const updatedPromotion = { ...promotion, usedCount: promotion.usedCount + 1 };
    await this.promotionRepository.save(updatedPromotion);

    return { discount, promoCodeId: promoCode.id };
  }
}
