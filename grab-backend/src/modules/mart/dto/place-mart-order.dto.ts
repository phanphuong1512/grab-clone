import {
  IsUUID,
  IsArray,
  ValidateNested,
  IsString,
  IsOptional,
  IsEnum,
  IsNumber,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SubstitutionPreference } from '../../../database/entities/mart-order.entity';

export class MartOrderItemDto {
  @ApiProperty()
  @IsUUID()
  productId: string;

  @ApiProperty()
  @IsNumber()
  @Min(1)
  quantity: number;
}

export class PlaceMartOrderDto {
  @ApiProperty()
  @IsUUID()
  storeId: string;

  @ApiProperty({ type: [MartOrderItemDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => MartOrderItemDto)
  items: MartOrderItemDto[];

  @ApiProperty()
  @IsString()
  deliveryAddress: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  lat?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  lng?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  paymentMethod?: string;

  @ApiPropertyOptional({ enum: SubstitutionPreference })
  @IsOptional()
  @IsEnum(SubstitutionPreference)
  substitutionPreference?: SubstitutionPreference;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  deliverySlotStart?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  deliverySlotEnd?: string;
}
