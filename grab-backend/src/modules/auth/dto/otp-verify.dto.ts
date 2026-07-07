import { IsString, Length } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class OtpVerifyDto {
  @ApiProperty({ description: 'Phone number' })
  @IsString()
  phone: string;

  @ApiProperty({ description: '6-digit OTP code', minLength: 6, maxLength: 6 })
  @IsString()
  @Length(6, 6)
  code: string;
}
