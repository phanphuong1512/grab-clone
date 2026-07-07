import {
  IsString,
  IsEnum,
  IsNumber,
  IsOptional,
  IsLatitude,
  IsLongitude,
  Min,
  ValidateNested,
} from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { ParcelType, ExpressPaymentMethod } from '../../../database/entities/express-order.entity';

export class LocationDto {
  @ApiProperty({ description: 'Latitude' })
  @IsLatitude()
  latitude: number;

  @ApiProperty({ description: 'Longitude' })
  @IsLongitude()
  longitude: number;
}

export class CreateExpressOrderDto {
  @ApiProperty({ description: 'Pickup location', type: LocationDto })
  @ValidateNested()
  @Type(() => LocationDto)
  pickupLocation: LocationDto;

  @ApiProperty({ description: 'Pickup address' })
  @IsString()
  pickupAddress: string;

  @ApiProperty({ description: 'Dropoff location', type: LocationDto })
  @ValidateNested()
  @Type(() => LocationDto)
  dropoffLocation: LocationDto;

  @ApiProperty({ description: 'Dropoff address' })
  @IsString()
  dropoffAddress: string;

  @ApiProperty({ description: 'Parcel type', enum: ParcelType })
  @IsEnum(ParcelType)
  parcelType: ParcelType;

  @ApiProperty({ description: 'Parcel weight in kg' })
  @IsNumber()
  @Min(0.1)
  parcelWeight: number;

  @ApiPropertyOptional({ description: 'Parcel description' })
  @IsOptional()
  @IsString()
  parcelDescription?: string;

  @ApiPropertyOptional({ description: 'Insurance amount' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  insuranceAmount?: number;

  @ApiPropertyOptional({ description: 'Cash on delivery amount' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  codAmount?: number;

  @ApiProperty({ description: 'Recipient name' })
  @IsString()
  recipientName: string;

  @ApiProperty({ description: 'Recipient phone' })
  @IsString()
  recipientPhone: string;

  @ApiProperty({ description: 'Payment method', enum: ExpressPaymentMethod })
  @IsEnum(ExpressPaymentMethod)
  paymentMethod: ExpressPaymentMethod;
}
