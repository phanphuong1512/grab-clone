import { Injectable, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { RideType } from '../../database/entities/ride-request.entity';

const DEFAULT_SEARCH_RADIUS_KM = 5;
const MAX_SEARCH_RADIUS_KM = 15;
const RADIUS_STEP_KM = 5;

const RIDE_TYPE_DRIVER_MAP: Record<RideType, string[]> = {
  [RideType.BIKE]: ['motorcycle', 'bicycle'],
  [RideType.ECONOMY]: ['car'],
  [RideType.STANDARD]: ['car'],
  [RideType.PREMIUM]: ['car'],
  [RideType.XL]: ['van', 'car'],
};

export interface DriverMatch {
  driverId: string;
  distanceKm: number;
  rating: number;
  score: number;
}

@Injectable()
export class RideMatchingService {
  private readonly logger = new Logger(RideMatchingService.name);

  constructor(
    @InjectRepository(Driver)
    private readonly driverRepository: Repository<Driver>,
  ) {}

  async findNearestDriver(
    lat: number,
    lng: number,
    rideType: RideType,
  ): Promise<DriverMatch | null> {
    let radiusKm = DEFAULT_SEARCH_RADIUS_KM;

    while (radiusKm <= MAX_SEARCH_RADIUS_KM) {
      const drivers = await this.findDriversInRadius(lat, lng, radiusKm, rideType);

      if (drivers.length > 0) {
        const bestMatch = this.scoreDrivers(drivers);
        this.logger.log(
          `Found ${drivers.length} drivers within ${radiusKm}km, best match: ${bestMatch.driverId}`,
        );
        return bestMatch;
      }

      radiusKm += RADIUS_STEP_KM;
    }

    this.logger.warn(`No drivers found within ${MAX_SEARCH_RADIUS_KM}km radius`);
    return null;
  }

  private async findDriversInRadius(
    lat: number,
    lng: number,
    radiusKm: number,
    rideType: RideType,
  ): Promise<Array<{ id: string; rating: number; distance: number }>> {
    const radiusMeters = radiusKm * 1000;
    const pointWKT = `POINT(${lng} ${lat})`;

    const query = this.driverRepository
      .createQueryBuilder('driver')
      .select([
        'driver.id AS id',
        'driver.rating AS rating',
        `ST_DWithin(driver.currentLocation, ST_GeogFromText(:point), :radius) AS within_range`,
        `ST_Distance(driver.currentLocation, ST_GeogFromText(:point)) AS distance`,
      ])
      .where('driver.status = :status', { status: DriverStatus.ONLINE })
      .andWhere('driver.isVerified = :verified', { verified: true })
      .andWhere(
        `ST_DWithin(driver.currentLocation, ST_GeogFromText(:point), :radius)`,
      )
      .setParameters({ point: pointWKT, radius: radiusMeters })
      .orderBy('distance', 'ASC')
      .limit(10);

    const results = await query.getRawMany();

    return results.map((row) => ({
      id: row.id as string,
      rating: parseFloat(row.rating as string),
      distance: parseFloat(row.distance as string),
    }));
  }

  private scoreDrivers(
    drivers: Array<{ id: string; rating: number; distance: number }>,
  ): DriverMatch {
    const DISTANCE_WEIGHT = 0.6;
    const RATING_WEIGHT = 0.4;

    const maxDistance = Math.max(...drivers.map((d) => d.distance), 1);

    let bestDriver = drivers[0];
    let bestScore = -Infinity;

    for (const driver of drivers) {
      const normalizedDistance = 1 - driver.distance / maxDistance;
      const normalizedRating = driver.rating / 5;
      const score =
        normalizedDistance * DISTANCE_WEIGHT + normalizedRating * RATING_WEIGHT;

      if (score > bestScore) {
        bestScore = score;
        bestDriver = driver;
      }
    }

    return {
      driverId: bestDriver.id,
      distanceKm: bestDriver.distance / 1000,
      rating: bestDriver.rating,
      score: bestScore,
    };
  }
}
