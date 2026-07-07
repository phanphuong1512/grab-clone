import { IsNumber, IsPositive, IsUUID, IsEnum, IsString, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { OrderType, PaymentMethodEnum } from '../enums';

export class ProcessPaymentDto {
  @ApiProperty({ description: 'Order type', enum: OrderType })
  @IsEnum(OrderType)
  orderType: OrderType;

  @ApiProperty({ description: 'Order ID' })
  @IsUUID()
  orderId: string;

  @ApiProperty({ description: 'Payment amount', example: 75000 })
  @IsNumber()
  @IsPositive()
  amount: number;

  @ApiProperty({ description: 'Payment method', enum: PaymentMethodEnum })
  @IsEnum(PaymentMethodEnum)
  method: PaymentMethodEnum;

  @ApiPropertyOptional({ description: 'Additional metadata' })
  @IsOptional()
  metadata?: Record<string, unknown>;
}
