import { IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class OtpSendDto {
  @ApiProperty({ description: 'Phone number' })
  @IsString()
  phone: string;
}
