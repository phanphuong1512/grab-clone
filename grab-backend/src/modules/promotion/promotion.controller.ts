import {
  Controller,
  Get,
  Post,
  Body,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { PromotionService } from './promotion.service';
import { ReferralService } from './referral.service';
import { ApplyPromoDto, ClaimReferralDto } from './dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@ApiTags('promotions')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('promotions')
export class PromotionController {
  constructor(
    private readonly promotionService: PromotionService,
    private readonly referralService: ReferralService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'Get active promotions' })
  @ApiResponse({ status: 200, description: 'List of active promotions' })
  async getActivePromotions() {
    return this.promotionService.getActivePromotions();
  }

  @Post('apply')
  @ApiOperation({ summary: 'Apply a promo code' })
  @ApiResponse({ status: 200, description: 'Discount applied' })
  async applyPromoCode(
    @CurrentUser() user: { userId: string },
    @Body() dto: ApplyPromoDto,
  ) {
    return this.promotionService.applyPromoCode(user.userId, dto.code, dto.orderAmount);
  }

  @Get('referral')
  @ApiOperation({ summary: 'Get user referral info' })
  @ApiResponse({ status: 200, description: 'Referral details' })
  async getReferral(@CurrentUser() user: { userId: string }) {
    const referral = await this.referralService.getReferral(user.userId);
    if (!referral) {
      return this.referralService.createReferralCode(user.userId);
    }
    return referral;
  }

  @Post('referral/claim')
  @ApiOperation({ summary: 'Claim a referral code' })
  @ApiResponse({ status: 200, description: 'Referral claimed' })
  async claimReferral(
    @CurrentUser() user: { userId: string },
    @Body() dto: ClaimReferralDto,
  ) {
    return this.referralService.claimReferral(user.userId, dto.code);
  }
}
