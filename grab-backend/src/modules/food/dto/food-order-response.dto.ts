import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { FoodOrderStatus, PaymentStatus } from '../../../database/entities/food-order.entity';

export class FoodOrderItemResponseDto {
  @ApiProperty()
  id: string;

  @ApiProperty()
  menuItemId: string;

  @ApiProperty()
  name: string;

  @ApiProperty()
  quantity: number;

  @ApiProperty()
  unitPrice: number;

  @ApiPropertyOptional()
  variantSelections?: Record<string, unknown>;

  @ApiPropertyOptional()
  specialInstructions?: string;

  @ApiProperty()
  subtotal: number;
}

export class FoodOrderResponseDto {
  @ApiProperty()
  id: string;

  @ApiProperty()
  customerId: string;

  @ApiProperty()
  merchantId: string;

  @ApiPropertyOptional()
  deliveryPartnerId?: string;

  @ApiProperty({ enum: FoodOrderStatus })
  status: FoodOrderStatus;

  @ApiProperty()
  deliveryAddress: string;

  @ApiPropertyOptional()
  deliveryLocation?: string;

  @ApiProperty()
  subtotal: number;

  @ApiProperty()
  deliveryFee: number;

  @ApiProperty()
  platformFee: number;

  @ApiProperty()
  discount: number;

  @ApiProperty()
  tip: number;

  @ApiProperty()
  total: number;

  @ApiProperty()
  paymentMethod: string;

  @ApiProperty({ enum: PaymentStatus })
  paymentStatus: PaymentStatus;

  @ApiPropertyOptional()
  promoCode?: string;

  @ApiPropertyOptional()
  specialInstructions?: string;

  @ApiProperty()
  isGroupOrder: boolean;

  @ApiPropertyOptional()
  groupOrderId?: string;

  @ApiPropertyOptional()
  scheduledAt?: Date;

  @ApiPropertyOptional()
  photoProofUrl?: string;

  @ApiPropertyOptional()
  confirmedAt?: Date;

  @ApiPropertyOptional()
  readyAt?: Date;

  @ApiPropertyOptional()
  pickedUpAt?: Date;

  @ApiPropertyOptional()
  deliveredAt?: Date;

  @ApiPropertyOptional()
  cancelledAt?: Date;

  @ApiProperty()
  createdAt: Date;

  @ApiProperty()
  updatedAt: Date;

  @ApiPropertyOptional({ type: [FoodOrderItemResponseDto] })
  items?: FoodOrderItemResponseDto[];
}
