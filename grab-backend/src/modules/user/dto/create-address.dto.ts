import { IsString, IsOptional, IsBoolean } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateAddressDto {
  @ApiProperty({ description: 'Address label (e.g., Home, Work)' })
  @IsString()
  label: string;

  @ApiProperty({ description: 'Full address' })
  @IsString()
  address: string;

  @ApiProperty({ description: 'Location coordinates (PostGIS point)', required: false })
  @IsOptional()
  @IsString()
  location?: string;

  @ApiProperty({ description: 'Set as default address', required: false })
  @IsOptional()
  @IsBoolean()
  isDefault?: boolean;
}
