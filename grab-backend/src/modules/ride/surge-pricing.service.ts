import { Injectable, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { SurgeZone } from '../../database/entities/surge-zone.entity';

const DEFAULT_MULTIPLIER = 1.0;
const MIN_DEMAND_SUPPLY_RATIO = 1.0;
const RATIO_MULTIPLIER_STEP = 0.25;

export interface SurgeInfo {
  multiplier: number;
  zoneName: string | null;
  isSurging: boolean;
}

@Injectable()
export class SurgePricingService {
  private readonly logger = new Logger(SurgePricingService.name);

  constructor(
    @InjectRepository(SurgeZone)
    private readonly surgeZoneRepository: Repository<SurgeZone>,
  ) {}

  async calculateSurge(lat: number, lng: number): Promise<SurgeInfo> {
    const zone = await this.findActiveZone(lat, lng);

    if (!zone) {
      return {
        multiplier: DEFAULT_MULTIPLIER,
        zoneName: null,
        isSurging: false,
      };
    }

    const demandSupplyRatio = await this.getDemandSupplyRatio(lat, lng);
    const calculatedMultiplier = this.computeMultiplier(
      zone.multiplier,
      demandSupplyRatio,
    );

    this.logger.log(
      `Surge in zone "${zone.name}": base=${zone.multiplier}, ratio=${demandSupplyRatio}, final=${calculatedMultiplier}`,
    );

    return {
      multiplier: calculatedMultiplier,
      zoneName: zone.name,
      isSurging: calculatedMultiplier > DEFAULT_MULTIPLIER,
    };
  }

  private async findActiveZone(
    lat: number,
    lng: number,
  ): Promise<SurgeZone | null> {
    const pointWKT = `POINT(${lng} ${lat})`;
    const now = new Date();
    const currentTime = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:00`;

    const zone = await this.surgeZoneRepository
      .createQueryBuilder('zone')
      .where('zone.isActive = :active', { active: true })
      .andWhere(
        `ST_Contains(zone.polygon, ST_GeogFromText(:point))`,
      )
      .andWhere(
        '(zone.timeStart IS NULL OR zone.timeStart <= :now)',
        { now: currentTime },
      )
      .andWhere(
        '(zone.timeEnd IS NULL OR zone.timeEnd >= :now)',
        { now: currentTime },
      )
      .setParameters({ point: pointWKT })
      .getOne();

    return zone ?? null;
  }

  private async getDemandSupplyRatio(
    lat: number,
    lng: number,
  ): Promise<number> {
    const radiusMeters = 3000;
    const pointWKT = `POINT(${lng} ${lat})`;

    const result = await this.surgeZoneRepository.manager.query(
      `SELECT
        (SELECT COUNT(*) FROM ride_requests
         WHERE status IN ('pending', 'matched')
         AND ST_DWithin(pickupLocation, ST_GeogFromText($1), $2)) AS demand,
        (SELECT COUNT(*) FROM drivers
         WHERE status = 'online'
         AND isVerified = true
         AND ST_DWithin(currentLocation, ST_GeogFromText($1), $2)) AS supply`,
      [pointWKT, radiusMeters],
    );

    const demand = parseInt(result[0]?.demand ?? '0', 10);
    const supply = parseInt(result[0]?.supply ?? '1', 10);

    return supply > 0 ? demand / supply : demand;
  }

  private computeMultiplier(
    baseMultiplier: number,
    demandSupplyRatio: number,
  ): number {
    if (demandSupplyRatio <= MIN_DEMAND_SUPPLY_RATIO) {
      return baseMultiplier;
    }

    const extraRatio = demandSupplyRatio - MIN_DEMAND_SUPPLY_RATIO;
    const steps = Math.floor(extraRatio / RATIO_MULTIPLIER_STEP);
    const computed = baseMultiplier + steps * RATIO_MULTIPLIER_STEP;

    return Math.min(Math.round(computed * 100) / 100, 5.0);
  }
}
