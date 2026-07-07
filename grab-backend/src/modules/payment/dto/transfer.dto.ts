import { IsNumber, IsPositive, IsUUID, IsOptional, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class TransferDto {
  @ApiProperty({ description: 'Recipient user ID' })
  @IsUUID()
  toUserId: string;

  @ApiProperty({ description: 'Transfer amount', example: 50000 })
  @IsNumber()
  @IsPositive()
  amount: number;

  @ApiProperty({ description: 'Transfer description', required: false })
  @IsOptional()
  @IsString()
  description?: string;
}
