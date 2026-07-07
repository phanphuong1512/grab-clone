import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { RatingService } from './rating.service';
import { CreateRatingDto } from './dto';
import { PaginationDto } from '../../common/dto/pagination.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RatingTargetType } from '../../database/entities/rating.entity';

@ApiTags('ratings')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('ratings')
export class RatingController {
  constructor(private readonly ratingService: RatingService) {}

  @Post()
  @ApiOperation({ summary: 'Create a rating' })
  @ApiResponse({ status: 201, description: 'Rating created' })
  async createRating(
    @CurrentUser() user: { userId: string },
    @Body() dto: CreateRatingDto,
  ) {
    return this.ratingService.createRating(user.userId, dto);
  }

  @Get(':targetType/:targetId')
  @ApiOperation({ summary: 'Get ratings for a target' })
  @ApiResponse({ status: 200, description: 'Paginated ratings with average' })
  async getRatings(
    @Param('targetType') targetType: RatingTargetType,
    @Param('targetId') targetId: string,
    @Query() pagination: PaginationDto,
  ) {
    const [ratings, average] = await Promise.all([
      this.ratingService.getRatings(targetType, targetId, pagination),
      this.ratingService.getAverageRating(targetType, targetId),
    ]);

    return { ...ratings, average };
  }
}
