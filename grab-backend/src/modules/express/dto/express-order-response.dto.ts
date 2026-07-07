import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  ExpressOrderStatus,
  ParcelType,
  ExpressPaymentMethod,
  ExpressPaymentStatus,
} from '../../../database/entities/express-order.entity';

export class ExpressOrderResponseDto {
  @ApiProperty({ description: 'Order ID' })
  id: string;

  @ApiProperty({ description: 'Customer ID' })
  customerId: string;

  @ApiPropertyOptional({ description: 'Delivery partner ID' })
  deliveryPartnerId?: string;

  @ApiProperty({ description: 'Order status', enum: ExpressOrderStatus })
  status: ExpressOrderStatus;

  @ApiProperty({ description: 'Pickup address' })
  pickupAddress: string;

  @ApiProperty({ description: 'Dropoff address' })
  dropoffAddress: string;

  @ApiProperty({ description: 'Parcel type', enum: ParcelType })
  parcelType: ParcelType;

  @ApiProperty({ description: 'Parcel weight in kg' })
  parcelWeight: number;

  @ApiPropertyOptional({ description: 'Parcel description' })
  parcelDescription?: string;

  @ApiProperty({ description: 'Estimated price' })
  estimatedPrice: number;

  @ApiPropertyOptional({ description: 'Actual price' })
  actualPrice?: number;

  @ApiProperty({ description: 'Delivery fee' })
  deliveryFee: number;

  @ApiProperty({ description: 'Insurance amount' })
  insuranceAmount: number;

  @ApiProperty({ description: 'COD amount' })
  codAmount: number;

  @ApiProperty({ description: 'Recipient name' })
  recipientName: string;

  @ApiProperty({ description: 'Recipient phone' })
  recipientPhone: string;

  @ApiProperty({ description: 'Payment method', enum: ExpressPaymentMethod })
  paymentMethod: ExpressPaymentMethod;

  @ApiProperty({ description: 'Payment status', enum: ExpressPaymentStatus })
  paymentStatus: ExpressPaymentStatus;

  @ApiPropertyOptional({ description: 'Photo proof URL' })
  photoProofUrl?: string;

  @ApiPropertyOptional({ description: 'Signature URL' })
  signatureUrl?: string;

  @ApiPropertyOptional({ description: 'Assigned at timestamp' })
  assignedAt?: Date;

  @ApiPropertyOptional({ description: 'Picked up at timestamp' })
  pickedUpAt?: Date;

  @ApiPropertyOptional({ description: 'In transit at timestamp' })
  inTransitAt?: Date;

  @ApiPropertyOptional({ description: 'Delivered at timestamp' })
  deliveredAt?: Date;

  @ApiPropertyOptional({ description: 'Cancelled at timestamp' })
  cancelledAt?: Date;

  @ApiProperty({ description: 'Created at timestamp' })
  createdAt: Date;

  @ApiProperty({ description: 'Updated at timestamp' })
  updatedAt: Date;
}
