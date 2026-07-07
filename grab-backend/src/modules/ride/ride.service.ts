import {
  Injectable,
  NotFoundException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import {
  RideRequest,
  RideRequestStatus,
  RideType,
} from '../../database/entities/ride-request.entity';
import { RideTrip, PaymentStatus } from '../../database/entities/ride-trip.entity';
import { Driver, DriverStatus } from '../../database/entities/driver.entity';
import { WebsocketGateway } from '../../websocket/websocket.gateway';
import { RideMatchingService, DriverMatch } from './ride-matching.service';
import { SurgePricingService } from './surge-pricing.service';
import { CreateRideRequestDto } from './dto/create-ride-request.dto';
import { FareEstimateDto } from './dto/fare-estimate.dto';
import { RideResponseDto } from './dto/ride-response.dto';

const BASE_FARE: Record<RideType, number> = {
  [RideType.BIKE]: 2.0,
  [RideType.ECONOMY]: 3.5,
  [RideType.STANDARD]: 5.0,
  [RideType.PREMIUM]: 8.0,
  [RideType.XL]: 10.0,
};

const PER_KM_RATE: Record<RideType, number> = {
  [RideType.BIKE]: 0.5,
  [RideType.ECONOMY]: 0.8,
  [RideType.STANDARD]: 1.2,
  [RideType.PREMIUM]: 2.0,
  [RideType.XL]: 1.5,
};

const PER_MINUTE_RATE: Record<RideType, number> = {
  [RideType.BIKE]: 0.1,
  [RideType.ECONOMY]: 0.15,
  [RideType.STANDARD]: 0.2,
  [RideType.PREMIUM]: 0.35,
  [RideType.XL]: 0.25,
};

const AVERAGE_SPEED_KMH = 30;

const MATCHING_TIMEOUT_SECONDS = 30;

@Injectable()
export class RideService {
  private readonly logger = new Logger(RideService.name);

  constructor(
    @InjectRepository(RideRequest)
    private readonly rideRequestRepository: Repository<RideRequest>,
    @InjectRepository(RideTrip)
    private readonly rideTripRepository: Repository<RideTrip>,
    @InjectRepository(Driver)
    private readonly driverRepository: Repository<Driver>,
    private readonly rideMatchingService: RideMatchingService,
    private readonly surgePricingService: SurgePricingService,
    private readonly websocketGateway: WebsocketGateway,
  ) {}

  async createRequest(
    customerId: string,
    dto: CreateRideRequestDto,
  ): Promise<RideResponseDto> {
    const { estimatedFare, surgeMultiplier, distanceKm, durationMin } =
      await this.estimateFareDetails(dto);

    const pickupLocation = this.createPointWKT(dto.pickupLng, dto.pickupLat);
    const dropoffLocation = this.createPointWKT(dto.dropoffLng, dto.dropoffLat);

    const rideRequest = this.rideRequestRepository.create({
      customerId,
      status: RideRequestStatus.PENDING,
      rideType: dto.rideType,
      pickupLocation,
      pickupAddress: dto.pickupAddress,
      dropoffLocation,
      dropoffAddress: dto.dropoffAddress,
      stops: dto.stops ?? [],
      estimatedFare,
      distanceKm,
      durationMin,
      surgeMultiplier,
      notes: dto.notes,
    });

    const saved = await this.rideRequestRepository.save(rideRequest);

    this.emitEvent('ride:request:new', saved.driverId, this.toResponseDto(saved));

    this.tryMatchDriver(saved).catch((err) =>
      this.logger.error(`Driver matching failed for ride ${saved.id}`, err),
    );

    return this.toResponseDto(saved);
  }

  async estimateFare(
    dto: CreateRideRequestDto,
  ): Promise<FareEstimateDto> {
    const { estimatedFare, surgeMultiplier, distanceKm, durationMin } =
      await this.estimateFareDetails(dto);

    return {
      rideType: dto.rideType,
      baseFare: BASE_FARE[dto.rideType],
      distanceKm,
      durationMin,
      surgeMultiplier,
      estimatedFare,
      currency: 'USD',
    };
  }

  async getRequest(rideId: string): Promise<RideResponseDto> {
    const ride = await this.findRideById(rideId);
    return this.toResponseDto(ride);
  }

  async acceptRide(
    rideId: string,
    driverId: string,
  ): Promise<RideResponseDto> {
    const ride = await this.findRideById(rideId);

    if (ride.status !== RideRequestStatus.PENDING) {
      throw new BadRequestException(
        `Cannot accept ride in "${ride.status}" status`,
      );
    }

    const driver = await this.driverRepository.findOne({
      where: { id: driverId },
    });

    if (!driver || driver.status !== DriverStatus.ONLINE) {
      throw new BadRequestException('Driver is not available');
    }

    const updatedRide = {
      ...ride,
      driverId,
      status: RideRequestStatus.MATCHED,
      matchedAt: new Date(),
    };

    const saved = await this.rideRequestRepository.save(updatedRide);

    await this.driverRepository.save({
      ...driver,
      status: DriverStatus.BUSY,
    });

    this.emitStatusChange(saved);

    return this.toResponseDto(saved);
  }

  async arriveAtPickup(
    rideId: string,
    driverId: string,
  ): Promise<RideResponseDto> {
    const ride = await this.findRideById(rideId);

    if (ride.status !== RideRequestStatus.MATCHED) {
      throw new BadRequestException(
        `Cannot mark arrived in "${ride.status}" status`,
      );
    }

    if (ride.driverId !== driverId) {
      throw new BadRequestException('Driver is not assigned to this ride');
    }

    const updatedRide = {
      ...ride,
      status: RideRequestStatus.ARRIVED,
    };

    const saved = await this.rideRequestRepository.save(updatedRide);
    this.emitStatusChange(saved);

    return this.toResponseDto(saved);
  }

  async startTrip(
    rideId: string,
    driverId: string,
  ): Promise<RideResponseDto> {
    const ride = await this.findRideById(rideId);

    if (
      ride.status !== RideRequestStatus.ARRIVED &&
      ride.status !== RideRequestStatus.MATCHED
    ) {
      throw new BadRequestException(
        `Cannot start trip in "${ride.status}" status`,
      );
    }

    if (ride.driverId !== driverId) {
      throw new BadRequestException('Driver is not assigned to this ride');
    }

    const updatedRide = {
      ...ride,
      status: RideRequestStatus.IN_PROGRESS,
      startedAt: new Date(),
    };

    const saved = await this.rideRequestRepository.save(updatedRide);
    this.emitStatusChange(saved);

    return this.toResponseDto(saved);
  }

  async completeTrip(
    rideId: string,
    driverId: string,
  ): Promise<RideResponseDto> {
    const ride = await this.findRideById(rideId);

    if (ride.status !== RideRequestStatus.IN_PROGRESS) {
      throw new BadRequestException(
        `Cannot complete trip in "${ride.status}" status`,
      );
    }

    if (ride.driverId !== driverId) {
      throw new BadRequestException('Driver is not assigned to this ride');
    }

    const now = new Date();
    const durationMin = ride.startedAt
      ? Math.ceil((now.getTime() - ride.startedAt.getTime()) / 60000)
      : ride.durationMin ?? 0;

    const actualFare = this.computeActualFare(
      ride.rideType,
      ride.distanceKm ?? 0,
      durationMin,
      ride.surgeMultiplier,
    );

    const updatedRide = {
      ...ride,
      status: RideRequestStatus.COMPLETED,
      actualFare,
      durationMin,
      completedAt: now,
    };

    const saved = await this.rideRequestRepository.save(updatedRide);

    await this.createTripRecord(saved);

    const driver = await this.driverRepository.findOne({
      where: { id: driverId },
    });

    if (driver) {
      await this.driverRepository.save({
        ...driver,
        status: DriverStatus.ONLINE,
        totalTrips: driver.totalTrips + 1,
        totalEarnings: Number(driver.totalEarnings) + actualFare,
      });
    }

    this.emitStatusChange(saved);

    return this.toResponseDto(saved);
  }

  async cancelRide(
    rideId: string,
    userId: string,
    reason?: string,
  ): Promise<RideResponseDto> {
    const ride = await this.findRideById(rideId);

    if (
      ride.status === RideRequestStatus.COMPLETED ||
      ride.status === RideRequestStatus.CANCELLED
    ) {
      throw new BadRequestException(
        `Cannot cancel ride in "${ride.status}" status`,
      );
    }

    const isCustomer = ride.customerId === userId;
    const isDriver = ride.driverId === userId;

    if (!isCustomer && !isDriver) {
      throw new BadRequestException('User is not part of this ride');
    }

    const updatedRide = {
      ...ride,
      status: RideRequestStatus.CANCELLED,
      cancelledAt: new Date(),
      notes: reason ? `Cancelled: ${reason}` : ride.notes,
    };

    const saved = await this.rideRequestRepository.save(updatedRide);

    if (ride.driverId) {
      const driver = await this.driverRepository.findOne({
        where: { id: ride.driverId },
      });

      if (driver) {
        await this.driverRepository.save({
          ...driver,
          status: DriverStatus.ONLINE,
        });
      }
    }

    this.emitStatusChange(saved);

    return this.toResponseDto(saved);
  }

  async getHistory(
    userId: string,
    role: string,
    page: number,
    limit: number,
  ): Promise<{ data: RideResponseDto[]; total: number }> {
    const column = role === 'driver' ? 'driverId' : 'customerId';

    const [rides, total] = await this.rideRequestRepository.findAndCount({
      where: { [column]: userId },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return {
      data: rides.map((r) => this.toResponseDto(r)),
      total,
    };
  }

  private async findRideById(rideId: string): Promise<RideRequest> {
    const ride = await this.rideRequestRepository.findOne({
      where: { id: rideId },
    });

    if (!ride) {
      throw new NotFoundException(`Ride ${rideId} not found`);
    }

    return ride;
  }

  private async estimateFareDetails(
    dto: CreateRideRequestDto,
  ): Promise<{
    estimatedFare: number;
    surgeMultiplier: number;
    distanceKm: number;
    durationMin: number;
  }> {
    const distanceKm = this.haversineDistance(
      dto.pickupLat,
      dto.pickupLng,
      dto.dropoffLat,
      dto.dropoffLng,
    );

    const durationMin = Math.ceil((distanceKm / AVERAGE_SPEED_KMH) * 60);

    const surgeInfo = await this.surgePricingService.calculateSurge(
      dto.pickupLat,
      dto.pickupLng,
    );

    const baseFare = BASE_FARE[dto.rideType];
    const distanceCharge = distanceKm * PER_KM_RATE[dto.rideType];
    const timeCharge = durationMin * PER_MINUTE_RATE[dto.rideType];

    const estimatedFare =
      Math.round(
        (baseFare + distanceCharge + timeCharge) * surgeInfo.multiplier * 100,
      ) / 100;

    return {
      estimatedFare,
      surgeMultiplier: surgeInfo.multiplier,
      distanceKm: Math.round(distanceKm * 100) / 100,
      durationMin,
    };
  }

  private async tryMatchDriver(ride: RideRequest): Promise<void> {
    const match = await this.rideMatchingService.findNearestDriver(
      parseFloat(String(ride.pickupLocation).split('(')[1]?.split(' ')[1] ?? '0'),
      parseFloat(String(ride.pickupLocation).split('(')[1]?.split(' ')[0] ?? '0'),
      ride.rideType,
    );

    if (!match) {
      this.logger.warn(`No driver found for ride ${ride.id}`);
      return;
    }

    const freshRide = await this.rideRequestRepository.findOne({
      where: { id: ride.id },
    });

    if (!freshRide || freshRide.status !== RideRequestStatus.PENDING) {
      return;
    }

    this.emitEvent('ride:request:new', match.driverId, this.toResponseDto(freshRide));
  }

  private computeActualFare(
    rideType: RideType,
    distanceKm: number,
    durationMin: number,
    surgeMultiplier: number,
  ): number {
    const baseFare = BASE_FARE[rideType];
    const distanceCharge = distanceKm * PER_KM_RATE[rideType];
    const timeCharge = durationMin * PER_MINUTE_RATE[rideType];

    return (
      Math.round(
        (baseFare + distanceCharge + timeCharge) * surgeMultiplier * 100,
      ) / 100
    );
  }

  private async createTripRecord(ride: RideRequest): Promise<RideTrip> {
    const distanceKm = ride.distanceKm ?? 0;
    const durationMin = ride.durationMin ?? 0;
    const rideType = ride.rideType;
    const surgeMultiplier = ride.surgeMultiplier;

    const baseFare = BASE_FARE[rideType];
    const distanceCharge = distanceKm * PER_KM_RATE[rideType];
    const timeCharge = durationMin * PER_MINUTE_RATE[rideType];
    const subtotal = baseFare + distanceCharge + timeCharge;
    const surgeCharge = subtotal * (surgeMultiplier - 1);

    const trip = this.rideTripRepository.create({
      rideRequestId: ride.id,
      customerId: ride.customerId,
      driverId: ride.driverId!,
      fareBreakdown: {
        baseFare,
        distanceCharge: Math.round(distanceCharge * 100) / 100,
        timeCharge: Math.round(timeCharge * 100) / 100,
        surgeCharge: Math.round(surgeCharge * 100) / 100,
        tolls: 0,
        discount: 0,
      },
      totalFare: ride.actualFare ?? 0,
      paymentStatus: PaymentStatus.PENDING,
    });

    return this.rideTripRepository.save(trip);
  }

  private haversineDistance(
    lat1: number,
    lng1: number,
    lat2: number,
    lng2: number,
  ): number {
    const R = 6371;
    const dLat = this.toRad(lat2 - lat1);
    const dLng = this.toRad(lng2 - lng1);

    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(this.toRad(lat1)) *
        Math.cos(this.toRad(lat2)) *
        Math.sin(dLng / 2) *
        Math.sin(dLng / 2);

    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  private toRad(deg: number): number {
    return deg * (Math.PI / 180);
  }

  private createPointWKT(lng: number, lat: number): string {
    return `POINT(${lng} ${lat})`;
  }

  private toResponseDto(ride: RideRequest): RideResponseDto {
    const coords = this.parsePointWKT(ride.pickupLocation);
    const dropoffCoords = this.parsePointWKT(ride.dropoffLocation);

    return {
      id: ride.id,
      customerId: ride.customerId,
      driverId: ride.driverId ?? undefined,
      status: ride.status,
      rideType: ride.rideType,
      pickupLat: coords.lat,
      pickupLng: coords.lng,
      pickupAddress: ride.pickupAddress,
      dropoffLat: dropoffCoords.lat,
      dropoffLng: dropoffCoords.lng,
      dropoffAddress: ride.dropoffAddress,
      stops: ride.stops,
      estimatedFare: ride.estimatedFare ?? undefined,
      actualFare: ride.actualFare ?? undefined,
      distanceKm: ride.distanceKm ?? undefined,
      durationMin: ride.durationMin ?? undefined,
      surgeMultiplier: ride.surgeMultiplier,
      paymentMethod: ride.paymentMethod ?? undefined,
      notes: ride.notes ?? undefined,
      matchedAt: ride.matchedAt ?? undefined,
      startedAt: ride.startedAt ?? undefined,
      completedAt: ride.completedAt ?? undefined,
      cancelledAt: ride.cancelledAt ?? undefined,
      createdAt: ride.createdAt,
    };
  }

  private parsePointWKT(wkt: string): { lat: number; lng: number } {
    const match = String(wkt).match(/POINT\(([-\d.]+) ([-\d.]+)\)/);
    if (!match) {
      return { lat: 0, lng: 0 };
    }
    return { lng: parseFloat(match[1]), lat: parseFloat(match[2]) };
  }

  private emitEvent(event: string, userId: string | undefined, data: unknown): void {
    if (userId) {
      this.websocketGateway.sendToUser(userId, event, data);
    }
  }

  private emitStatusChange(ride: RideRequest): void {
    const dto = this.toResponseDto(ride);

    this.emitEvent('ride:status:change', ride.customerId, dto);

    if (ride.driverId) {
      this.emitEvent('ride:status:change', ride.driverId, dto);
    }
  }
}
