import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class HotelResponseDto {
  @ApiProperty({ description: 'Merchant ID', format: 'uuid' })
  id: string;

  @ApiProperty({ description: 'Hotel name' })
  name: string;

  @ApiPropertyOptional({ description: 'Hotel description' })
  description?: string;

  @ApiProperty({ description: 'Hotel address' })
  address: string;

  @ApiPropertyOptional({ description: 'Location coordinates' })
  location?: string;

  @ApiProperty({ description: 'Hotel phone number' })
  phone: string;

  @ApiPropertyOptional({ description: 'Hotel email' })
  email?: string;

  @ApiPropertyOptional({ description: 'Logo URL' })
  logoUrl?: string;

  @ApiPropertyOptional({ description: 'Cover image URL' })
  coverUrl?: string;

  @ApiProperty({ description: 'Average rating', minimum: 0, maximum: 5 })
  rating: number;

  @ApiPropertyOptional({ description: 'Operating hours' })
  operatingHours?: Record<string, unknown>;

  @ApiProperty({ description: 'Available room count' })
  availableRoomCount: number;

  @ApiPropertyOptional({ description: 'Price range', type: Object })
  priceRange?: { min: number; max: number };
}
