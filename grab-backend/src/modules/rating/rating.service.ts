import { Injectable, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Rating, RatingTargetType } from '../../database/entities/rating.entity';
import { CreateRatingDto } from './dto';
import { PaginationDto } from '../../common/dto/pagination.dto';

@Injectable()
export class RatingService {
  constructor(
    @InjectRepository(Rating)
    private readonly ratingRepository: Repository<Rating>,
  ) {}

  async createRating(userId: string, dto: CreateRatingDto): Promise<Rating> {
    if (dto.score < 1 || dto.score > 5) {
      throw new BadRequestException('Score must be between 1 and 5');
    }

    const rating = this.ratingRepository.create({
      userId,
      targetType: dto.targetType,
      targetId: dto.targetId,
      orderId: dto.orderId,
      orderType: dto.orderType,
      score: dto.score,
      comment: dto.comment,
      photos: dto.photos ?? [],
    });

    return this.ratingRepository.save(rating);
  }

  async getRatings(
    targetType: RatingTargetType,
    targetId: string,
    pagination: PaginationDto,
  ): Promise<{ data: Rating[]; total: number }> {
    const { page = 1, limit = 20 } = pagination;

    const [data, total] = await this.ratingRepository.findAndCount({
      where: { targetType, targetId },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return { data, total };
  }

  async flagRating(ratingId: string): Promise<Rating> {
    const rating = await this.ratingRepository.findOne({
      where: { id: ratingId },
    });

    if (!rating) {
      throw new BadRequestException('Rating not found');
    }

    const flaggedRating = { ...rating, isFlagged: true };
    return this.ratingRepository.save(flaggedRating);
  }

  async getAverageRating(
    targetType: RatingTargetType,
    targetId: string,
  ): Promise<{ average: number; count: number }> {
    const result = await this.ratingRepository
      .createQueryBuilder('rating')
      .select('AVG(rating.score)', 'average')
      .addSelect('COUNT(*)', 'count')
      .where('rating.targetType = :targetType', { targetType })
      .andWhere('rating.targetId = :targetId', { targetId })
      .getRawOne();

    return {
      average: result.average ? parseFloat(result.average) : 0,
      count: parseInt(result.count, 10) || 0,
    };
  }
}
