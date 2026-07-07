import { IsUUID, IsDateString, IsObject, IsString, IsOptional, IsInt, Min, ValidateNested } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';

class GuestsDto {
  @ApiProperty({ description: 'Number of adults', minimum: 1 })
  @IsInt()
  @Min(1)
  adults: number;

  @ApiProperty({ description: 'Number of children', minimum: 0, default: 0 })
  @IsInt()
  @Min(0)
  children: number;
}

export class CreateBookingDto {
  @ApiProperty({ description: 'Hotel (merchant) ID', format: 'uuid' })
  @IsUUID()
  hotelId: string;

  @ApiProperty({ description: 'Room ID', format: 'uuid' })
  @IsUUID()
  roomId: string;

  @ApiProperty({ description: 'Check-in date (YYYY-MM-DD)' })
  @IsDateString()
  checkInDate: string;

  @ApiProperty({ description: 'Check-out date (YYYY-MM-DD)' })
  @IsDateString()
  checkOutDate: string;

  @ApiProperty({ description: 'Guest information' })
  @IsObject()
  @ValidateNested()
  @Type(() => GuestsDto)
  guests: GuestsDto;

  @ApiProperty({ description: 'Payment method (e.g., credit_card, wallet, cash)' })
  @IsString()
  paymentMethod: string;

  @ApiPropertyOptional({ description: 'Special requests or notes' })
  @IsOptional()
  @IsString()
  specialRequests?: string;
}
