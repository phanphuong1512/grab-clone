import { IsNumber, IsPositive, IsOptional, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class TopUpDto {
  @ApiProperty({ description: 'Amount to top up', example: 100000 })
  @IsNumber()
  @IsPositive()
  amount: number;

  @ApiProperty({ description: 'Currency code', required: false, default: 'VND' })
  @IsOptional()
  @IsString()
  currency?: string;

  @ApiProperty({ description: 'Payment reference', required: false })
  @IsOptional()
  @IsString()
  referenceId?: string;
}
