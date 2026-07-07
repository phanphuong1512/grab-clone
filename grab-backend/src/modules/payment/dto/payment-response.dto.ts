import { ApiProperty } from '@nestjs/swagger';
import { PaymentStatus, PaymentMethodEnum, OrderType } from '../enums';

export class PaymentResponseDto {
  @ApiProperty()
  id: string;

  @ApiProperty()
  orderId: string;

  @ApiProperty({ enum: OrderType })
  orderType: OrderType;

  @ApiProperty()
  amount: number;

  @ApiProperty({ enum: PaymentMethodEnum })
  method: PaymentMethodEnum;

  @ApiProperty({ enum: PaymentStatus })
  status: PaymentStatus;

  @ApiProperty({ required: false })
  transactionId?: string;

  @ApiProperty()
  createdAt: Date;
}
