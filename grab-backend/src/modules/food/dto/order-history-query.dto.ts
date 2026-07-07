import { IsOptional, IsEnum } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';
import { PaginationDto } from '../../../common/dto/pagination.dto';
import { FoodOrderStatus } from '../../../database/entities/food-order.entity';

export class OrderHistoryQueryDto extends PaginationDto {
  @ApiPropertyOptional({ enum: FoodOrderStatus, description: 'Filter by order status' })
  @IsOptional()
  @IsEnum(FoodOrderStatus)
  status?: FoodOrderStatus;
}
