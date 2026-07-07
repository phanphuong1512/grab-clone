import {
  IsString,
  IsArray,
  IsOptional,
  IsNumber,
  IsBoolean,
  IsDateString,
  ValidateNested,
  Min,
  ArrayMinSize,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class FoodOrderItemDto {
  @ApiProperty({ description: 'Menu item ID' })
  @IsString()
  menuItemId: string;

  @ApiProperty({ description: 'Item name' })
  @IsString()
  name: string;

  @ApiProperty({ description: 'Quantity', minimum: 1 })
  @IsNumber()
  @Min(1)
  quantity: number;

  @ApiProperty({ description: 'Unit price' })
  @IsNumber()
  unitPrice: number;

  @ApiPropertyOptional({ description: 'Variant selections as JSON' })
  @IsOptional()
  variantSelections?: Record<string, unknown>;

  @ApiPropertyOptional({ description: 'Special instructions for this item' })
  @IsOptional()
  @IsString()
  specialInstructions?: string;
}

export class PlaceFoodOrderDto {
  @ApiProperty({ description: 'Merchant ID' })
  @IsString()
  merchantId: string;

  @ApiProperty({ description: 'Order items', type: [FoodOrderItemDto] })
  @IsArray()
  @ArrayMinSize(1)
  @ValidateNested({ each: true })
  @Type(() => FoodOrderItemDto)
  items: FoodOrderItemDto[];

  @ApiProperty({ description: 'Delivery address' })
  @IsString()
  deliveryAddress: string;

  @ApiPropertyOptional({ description: 'Delivery location (PostGIS point)' })
  @IsOptional()
  @IsString()
  deliveryLocation?: string;

  @ApiProperty({ description: 'Payment method' })
  @IsString()
  paymentMethod: string;

  @ApiPropertyOptional({ description: 'Special instructions' })
  @IsOptional()
  @IsString()
  specialInstructions?: string;

  @ApiPropertyOptional({ description: 'Tip amount', minimum: 0 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  tip?: number;

  @ApiPropertyOptional({ description: 'Promo code' })
  @IsOptional()
  @IsString()
  promoCode?: string;

  @ApiPropertyOptional({ description: 'Scheduled delivery time' })
  @IsOptional()
  @IsDateString()
  scheduledAt?: string;

  @ApiPropertyOptional({ description: 'Whether this is a group order' })
  @IsOptional()
  @IsBoolean()
  isGroupOrder?: boolean;
}
