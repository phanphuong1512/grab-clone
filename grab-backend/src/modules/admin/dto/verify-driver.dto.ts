import { IsBoolean, IsOptional, IsString } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class VerifyDriverDto {
  @ApiProperty({ description: 'Whether to approve or reject the driver' })
  @IsBoolean()
  approved: boolean;

  @ApiPropertyOptional({ description: 'Rejection reason if not approved' })
  @IsOptional()
  @IsString()
  reason?: string;
}
