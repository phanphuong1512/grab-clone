import { IsOptional, IsString, IsNumber, IsEnum, Min, Max } from 'class-validator';
import { Type } from 'class-transformer';
import { ApiPropertyOptional } from '@nestjs/swagger';
import { PaginationDto } from '../../../common/dto/pagination.dto';

export class RestaurantQueryDto extends PaginationDto {
  @ApiPropertyOptional({ description: 'Search query' })
  @IsOptional()
  @IsString()
  search?: string;

  @ApiPropertyOptional({ description: 'Cuisine type filter' })
  @IsOptional()
  @IsString()
  cuisine?: string;

  @ApiPropertyOptional({ description: 'Minimum rating', minimum: 0, maximum: 5 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(5)
  @Type(() => Number)
  minRating?: number;

  @ApiPropertyOptional({ description: 'Maximum delivery time in minutes' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  @Type(() => Number)
  maxDeliveryTime?: number;

  @ApiPropertyOptional({ description: 'Minimum price level', minimum: 1, maximum: 4 })
  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(4)
  @Type(() => Number)
  priceRangeMin?: number;

  @ApiPropertyOptional({ description: 'Maximum price level', minimum: 1, maximum: 4 })
  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(4)
  @Type(() => Number)
  priceRangeMax?: number;

  @ApiPropertyOptional({ description: 'Dietary tag filter (e.g., vegan, halal)' })
  @IsOptional()
  @IsString()
  dietary?: string;

  @ApiPropertyOptional({ description: 'Longitude for geo search' })
  @IsOptional()
  @IsNumber()
  @Type(() => Number)
  longitude?: number;

  @ApiPropertyOptional({ description: 'Latitude for geo search' })
  @IsOptional()
  @IsNumber()
  @Type(() => Number)
  latitude?: number;

  @ApiPropertyOptional({ description: 'Search radius in meters', default: 5000 })
  @IsOptional()
  @IsNumber()
  @Min(100)
  @Type(() => Number)
  radius?: number;
}
