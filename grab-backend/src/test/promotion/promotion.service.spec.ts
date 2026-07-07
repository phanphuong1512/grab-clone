import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { BadRequestException } from '@nestjs/common';
import { PromotionService } from '../../modules/promotion/promotion.service';
import { Promotion, PromotionType } from '../../database/entities/promotion.entity';
import { PromoCode, PromoCodeType } from '../../database/entities/promo-code.entity';

describe('PromotionService', () => {
  let service: PromotionService;
  let promotionRepository: {
    find: jest.Mock;
    save: jest.Mock;
  };
  let promoCodeRepository: {
    findOne: jest.Mock;
    save: jest.Mock;
  };

  beforeEach(async () => {
    promotionRepository = {
      find: jest.fn(),
      save: jest.fn(),
    };

    promoCodeRepository = {
      findOne: jest.fn(),
      save: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        PromotionService,
        { provide: getRepositoryToken(Promotion), useValue: promotionRepository },
        { provide: getRepositoryToken(PromoCode), useValue: promoCodeRepository },
      ],
    }).compile();

    service = module.get<PromotionService>(PromotionService);
  });

  describe('getActivePromotions', () => {
    it('should return active promotions', async () => {
      const promotions = [{ id: '1', name: 'Summer Sale', isActive: true }];
      promotionRepository.find.mockResolvedValue(promotions);

      const result = await service.getActivePromotions();

      expect(result).toEqual(promotions);
    });
  });

  describe('validatePromoCode', () => {
    it('should return valid for active promo code', async () => {
      const promotion = {
        id: '1',
        isActive: true,
        startDate: new Date('2020-01-01'),
        endDate: new Date('2030-12-31'),
        usageLimit: 100,
        usedCount: 50,
      };
      const promoCode = {
        id: '1',
        code: 'SUMMER10',
        isActive: true,
        expiresAt: null,
        maxUses: null,
        usedCount: 0,
        promotion,
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.validatePromoCode('SUMMER10');

      expect(result.valid).toBe(true);
      expect(result.promotion).toEqual(promotion);
    });

    it('should return invalid for non-existent promo code', async () => {
      promoCodeRepository.findOne.mockResolvedValue(null);

      const result = await service.validatePromoCode('INVALID');

      expect(result.valid).toBe(false);
    });

    it('should return invalid for expired promo code', async () => {
      const promoCode = {
        id: '1',
        code: 'EXPIRED',
        isActive: true,
        expiresAt: new Date('2020-01-01'),
        maxUses: null,
        usedCount: 0,
        promotion: { isActive: true, startDate: new Date('2020-01-01'), endDate: new Date('2030-12-31'), usageLimit: null, usedCount: 0 },
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.validatePromoCode('EXPIRED');

      expect(result.valid).toBe(false);
    });

    it('should return invalid for exhausted promo code', async () => {
      const promoCode = {
        id: '1',
        code: 'EXHAUSTED',
        isActive: true,
        expiresAt: null,
        maxUses: 10,
        usedCount: 10,
        promotion: { isActive: true, startDate: new Date('2020-01-01'), endDate: new Date('2030-12-31'), usageLimit: null, usedCount: 0 },
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.validatePromoCode('EXHAUSTED');

      expect(result.valid).toBe(false);
    });
  });

  describe('applyPromoCode', () => {
    it('should apply percentage discount', async () => {
      const promotion = {
        id: '1',
        type: PromotionType.PERCENTAGE,
        value: 10,
        minOrderAmount: 50,
        maxDiscount: 20,
        isActive: true,
        startDate: new Date('2020-01-01'),
        endDate: new Date('2030-12-31'),
        usageLimit: 100,
        usedCount: 50,
      };
      const promoCode = {
        id: '1',
        code: 'PCT10',
        isActive: true,
        expiresAt: null,
        maxUses: null,
        usedCount: 0,
        promotion,
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.applyPromoCode('user1', 'PCT10', 100);

      expect(result.discount).toBe(10); // 10% of 100
      expect(result.promoCodeId).toBe('1');
    });

    it('should cap percentage discount at maxDiscount', async () => {
      const promotion = {
        id: '1',
        type: PromotionType.PERCENTAGE,
        value: 20,
        minOrderAmount: null,
        maxDiscount: 15,
        isActive: true,
        startDate: new Date('2020-01-01'),
        endDate: new Date('2030-12-31'),
        usageLimit: null,
        usedCount: 0,
      };
      const promoCode = {
        id: '1',
        code: 'PCT20',
        isActive: true,
        expiresAt: null,
        maxUses: null,
        usedCount: 0,
        promotion,
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.applyPromoCode('user1', 'PCT20', 200);

      expect(result.discount).toBe(15); // capped at maxDiscount
    });

    it('should apply fixed discount', async () => {
      const promotion = {
        id: '1',
        type: PromotionType.FIXED,
        value: 25,
        minOrderAmount: null,
        maxDiscount: null,
        isActive: true,
        startDate: new Date('2020-01-01'),
        endDate: new Date('2030-12-31'),
        usageLimit: null,
        usedCount: 0,
      };
      const promoCode = {
        id: '1',
        code: 'FIX25',
        isActive: true,
        expiresAt: null,
        maxUses: null,
        usedCount: 0,
        promotion,
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.applyPromoCode('user1', 'FIX25', 100);

      expect(result.discount).toBe(25);
    });

    it('should cap fixed discount at order amount', async () => {
      const promotion = {
        id: '1',
        type: PromotionType.FIXED,
        value: 50,
        minOrderAmount: null,
        maxDiscount: null,
        isActive: true,
        startDate: new Date('2020-01-01'),
        endDate: new Date('2030-12-31'),
        usageLimit: null,
        usedCount: 0,
      };
      const promoCode = {
        id: '1',
        code: 'FIX50',
        isActive: true,
        expiresAt: null,
        maxUses: null,
        usedCount: 0,
        promotion,
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      const result = await service.applyPromoCode('user1', 'FIX50', 30);

      expect(result.discount).toBe(30); // capped at order amount
    });

    it('should throw for below minimum order amount', async () => {
      const promotion = {
        id: '1',
        type: PromotionType.FIXED,
        value: 10,
        minOrderAmount: 50,
        maxDiscount: null,
        isActive: true,
        startDate: new Date('2020-01-01'),
        endDate: new Date('2030-12-31'),
        usageLimit: null,
        usedCount: 0,
      };
      const promoCode = {
        id: '1',
        code: 'MIN50',
        isActive: true,
        expiresAt: null,
        maxUses: null,
        usedCount: 0,
        promotion,
      };

      promoCodeRepository.findOne.mockResolvedValue(promoCode);

      await expect(
        service.applyPromoCode('user1', 'MIN50', 20),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw for invalid promo code', async () => {
      promoCodeRepository.findOne.mockResolvedValue(null);

      await expect(
        service.applyPromoCode('user1', 'INVALID', 100),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
