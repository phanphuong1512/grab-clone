import { IsEnum, IsNumber, IsLatitude, IsLongitude, Min, ValidateNested, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { ParcelType } from '../../../database/entities/express-order.entity';
import { LocationDto } from './create-express-order.dto';

export class PriceEstimateDto {
  @ApiProperty({ description: 'Pickup location', type: LocationDto })
  @ValidateNested()
  @Type(() => LocationDto)
  pickupLocation: LocationDto;

  @ApiProperty({ description: 'Dropoff location', type: LocationDto })
  @ValidateNested()
  @Type(() => LocationDto)
  dropoffLocation: LocationDto;

  @ApiProperty({ description: 'Parcel type', enum: ParcelType })
  @IsEnum(ParcelType)
  parcelType: ParcelType;

  @ApiPropertyOptional({ description: 'Parcel weight in kg' })
  @IsOptional()
  @IsNumber()
  @Min(0.1)
  parcelWeight?: number;
}
