import { IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class ClaimReferralDto {
  @ApiProperty()
  @IsString()
  code: string;
}
