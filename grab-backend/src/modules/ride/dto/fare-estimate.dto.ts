import { ApiProperty } from '@nestjs/swagger';
import { RideType } from '../../../database/entities/ride-request.entity';

export class FareEstimateDto {
  @ApiProperty({ enum: RideType })
  rideType: RideType;

  @ApiProperty({ description: 'Base fare amount' })
  baseFare: number;

  @ApiProperty({ description: 'Estimated distance in km' })
  distanceKm: number;

  @ApiProperty({ description: 'Estimated duration in minutes' })
  durationMin: number;

  @ApiProperty({ description: 'Current surge multiplier' })
  surgeMultiplier: number;

  @ApiProperty({ description: 'Estimated total fare' })
  estimatedFare: number;

  @ApiProperty({ description: 'Currency code' })
  currency: string;
}
