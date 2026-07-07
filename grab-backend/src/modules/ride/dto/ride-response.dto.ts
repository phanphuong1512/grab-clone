import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  RideRequestStatus,
  RideType,
} from '../../../database/entities/ride-request.entity';

export class RideResponseDto {
  @ApiProperty()
  id: string;

  @ApiProperty()
  customerId: string;

  @ApiPropertyOptional()
  driverId?: string;

  @ApiProperty({ enum: RideRequestStatus })
  status: RideRequestStatus;

  @ApiProperty({ enum: RideType })
  rideType: RideType;

  @ApiProperty()
  pickupLat: number;

  @ApiProperty()
  pickupLng: number;

  @ApiProperty()
  pickupAddress: string;

  @ApiProperty()
  dropoffLat: number;

  @ApiProperty()
  dropoffLng: number;

  @ApiProperty()
  dropoffAddress: string;

  @ApiProperty()
  stops: Array<{ lat: number; lng: number; address: string }>;

  @ApiPropertyOptional()
  estimatedFare?: number;

  @ApiPropertyOptional()
  actualFare?: number;

  @ApiPropertyOptional()
  distanceKm?: number;

  @ApiPropertyOptional()
  durationMin?: number;

  @ApiProperty()
  surgeMultiplier: number;

  @ApiPropertyOptional()
  paymentMethod?: string;

  @ApiPropertyOptional()
  notes?: string;

  @ApiPropertyOptional()
  matchedAt?: Date;

  @ApiPropertyOptional()
  startedAt?: Date;

  @ApiPropertyOptional()
  completedAt?: Date;

  @ApiPropertyOptional()
  cancelledAt?: Date;

  @ApiProperty()
  createdAt: Date;
}
