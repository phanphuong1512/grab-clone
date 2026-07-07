import { IsBoolean, IsOptional, IsString } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class VerifyMerchantDto {
  @ApiProperty({ description: 'Whether to approve or reject the merchant' })
  @IsBoolean()
  approved: boolean;

  @ApiPropertyOptional({ description: 'Rejection reason if not approved' })
  @IsOptional()
  @IsString()
  reason?: string;
}
