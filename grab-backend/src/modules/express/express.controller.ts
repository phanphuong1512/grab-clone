import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { ExpressService } from './express.service';
import { CreateExpressOrderDto } from './dto/create-express-order.dto';
import { PriceEstimateDto } from './dto/price-estimate.dto';
import { ExpressOrderResponseDto } from './dto/express-order-response.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ExpressOrderStatus } from '../../database/entities/express-order.entity';

@ApiTags('Express')
@Controller('express')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class ExpressController {
  constructor(private readonly expressService: ExpressService) {}

  @Post('orders')
  @ApiOperation({ summary: 'Create a new express delivery order' })
  @ApiResponse({ status: 201, description: 'Order created successfully', type: ExpressOrderResponseDto })
  async createOrder(
    @CurrentUser() user: { userId: string },
    @Body() dto: CreateExpressOrderDto,
  ): Promise<ExpressOrderResponseDto> {
    return this.expressService.createOrder(user.userId, dto);
  }

  @Get('estimate')
  @ApiOperation({ summary: 'Get price estimate for delivery' })
  @ApiResponse({ status: 200, description: 'Price estimate' })
  async estimatePrice(@Query() dto: PriceEstimateDto): Promise<{ estimatedPrice: number; deliveryFee: number }> {
    return this.expressService.estimatePrice(dto);
  }

  @Get('orders/:id')
  @ApiOperation({ summary: 'Get order details' })
  @ApiResponse({ status: 200, description: 'Order details', type: ExpressOrderResponseDto })
  async getOrder(@Param('id') orderId: string): Promise<ExpressOrderResponseDto> {
    return this.expressService.getOrder(orderId);
  }

  @Post('orders/:id/accept')
  @ApiOperation({ summary: 'Delivery partner accepts order' })
  @ApiResponse({ status: 200, description: 'Order accepted', type: ExpressOrderResponseDto })
  async acceptOrder(
    @CurrentUser() user: { userId: string },
    @Param('id') orderId: string,
  ): Promise<ExpressOrderResponseDto> {
    return this.expressService.acceptOrder(user.userId, orderId);
  }

  @Post('orders/:id/pickup')
  @ApiOperation({ summary: 'Mark order as picked up' })
  @ApiResponse({ status: 200, description: 'Order marked as picked up', type: ExpressOrderResponseDto })
  async markPickedUp(
    @CurrentUser() user: { userId: string },
    @Param('id') orderId: string,
  ): Promise<ExpressOrderResponseDto> {
    return this.expressService.markPickedUp(user.userId, orderId);
  }

  @Post('orders/:id/deliver')
  @ApiOperation({ summary: 'Mark order as delivered' })
  @ApiResponse({ status: 200, description: 'Order delivered', type: ExpressOrderResponseDto })
  async markDelivered(
    @CurrentUser() user: { userId: string },
    @Param('id') orderId: string,
    @Body() body: { photoUrl: string; signatureUrl?: string },
  ): Promise<ExpressOrderResponseDto> {
    return this.expressService.markDelivered(user.userId, orderId, body.photoUrl, body.signatureUrl);
  }

  @Get('orders/history')
  @ApiOperation({ summary: 'Get order history' })
  @ApiResponse({ status: 200, description: 'Order history' })
  async getHistory(
    @CurrentUser() user: { userId: string },
    @Query('status') status?: ExpressOrderStatus,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ): Promise<{ orders: ExpressOrderResponseDto[]; total: number }> {
    return this.expressService.getHistory(user.userId, { status, page, limit });
  }
}
