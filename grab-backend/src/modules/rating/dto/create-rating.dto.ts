import { IsEnum, IsUUID, IsInt, Min, Max, IsOptional, IsString, IsArray } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { RatingTargetType, RatingOrderType } from '../../../database/entities/rating.entity';

export class CreateRatingDto {
  @ApiProperty({ enum: RatingTargetType })
  @IsEnum(RatingTargetType)
  targetType: RatingTargetType;

  @ApiProperty()
  @IsUUID()
  targetId: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID()
  orderId?: string;

  @ApiPropertyOptional({ enum: RatingOrderType })
  @IsOptional()
  @IsEnum(RatingOrderType)
  orderType?: RatingOrderType;

  @ApiProperty({ minimum: 1, maximum: 5 })
  @IsInt()
  @Min(1)
  @Max(5)
  score: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  comment?: string;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  photos?: string[];
}
