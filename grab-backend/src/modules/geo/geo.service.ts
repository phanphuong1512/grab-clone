import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ServiceZone } from '../../database/entities/service-zone.entity';

const EARTH_RADIUS_KM = 6371;

@Injectable()
export class GeoService {
  constructor(
    @InjectRepository(ServiceZone)
    private readonly serviceZoneRepository: Repository<ServiceZone>,
  ) {}

  async geocode(address: string): Promise<{ lat: number; lng: number }> {
    // Stub: In production, integrate with Google Maps or similar geocoding API
    void address;
    return { lat: 0, lng: 0 };
  }

  async reverseGeocode(lat: number, lng: number): Promise<string> {
    // Stub: In production, integrate with Google Maps or similar geocoding API
    void lat;
    void lng;
    return 'Unknown address';
  }

  calculateDistance(
    lat1: number,
    lng1: number,
    lat2: number,
    lng2: number,
  ): number {
    const dLat = this.toRadians(lat2 - lat1);
    const dLng = this.toRadians(lng2 - lng1);

    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(this.toRadians(lat1)) *
        Math.cos(this.toRadians(lat2)) *
        Math.sin(dLng / 2) *
        Math.sin(dLng / 2);

    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

    return EARTH_RADIUS_KM * c;
  }

  async isWithinZone(lat: number, lng: number, zoneId: string): Promise<boolean> {
    const result = await this.serviceZoneRepository
      .createQueryBuilder('zone')
      .where('zone.id = :zoneId', { zoneId })
      .andWhere(
        'ST_Within(ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography, zone.polygon::geography)',
        { lat, lng },
      )
      .getCount();

    return result > 0;
  }

  async findNearby(
    lat: number,
    lng: number,
    radiusKm: number,
    entityType: string,
  ): Promise<Array<Record<string, unknown>>> {
    const radiusMeters = radiusKm * 1000;

    let tableName: string;
    switch (entityType) {
      case 'merchant':
        tableName = 'merchants';
        break;
      case 'driver':
        tableName = 'drivers';
        break;
      default:
        return [];
    }

    const results = await this.serviceZoneRepository.manager
      .createQueryBuilder()
      .select('*')
      .from(tableName, 'entity')
      .where(
        'ST_DWithin(entity.location::geography, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography, :radius)',
        { lat, lng, radius: radiusMeters },
      )
      .getRawMany();

    return results;
  }

  private toRadians(degrees: number): number {
    return degrees * (Math.PI / 180);
  }
}
