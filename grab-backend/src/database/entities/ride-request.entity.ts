import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { User } from './user.entity';
import { Driver } from './driver.entity';

export enum RideRequestStatus {
  PENDING = 'pending',
  MATCHED = 'matched',
  ARRIVED = 'arrived',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed',
  CANCELLED = 'cancelled',
}

export enum RideType {
  ECONOMY = 'economy',
  STANDARD = 'standard',
  PREMIUM = 'premium',
  XL = 'xl',
  BIKE = 'bike',
}

@Entity('ride_requests')
export class RideRequest {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  customerId: string;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'customerId' })
  customer: User;

  @Column({ nullable: true })
  driverId: string;

  @ManyToOne(() => Driver)
  @JoinColumn({ name: 'driverId' })
  driver: Driver;

  @Column({
    type: 'enum',
    enum: RideRequestStatus,
    default: RideRequestStatus.PENDING,
  })
  status: RideRequestStatus;

  @Column({ type: 'enum', enum: RideType })
  rideType: RideType;

  @Column({
    type: 'geography',
    spatialFeatureType: 'Point',
    srid: 4326,
  })
  pickupLocation: string;

  @Column()
  pickupAddress: string;

  @Column({
    type: 'geography',
    spatialFeatureType: 'Point',
    srid: 4326,
  })
  dropoffLocation: string;

  @Column()
  dropoffAddress: string;

  @Column({ type: 'jsonb', default: '[]' })
  stops: Array<{ lat: number; lng: number; address: string }>;

  @Column({ type: 'decimal', precision: 12, scale: 2, nullable: true })
  estimatedFare: number;

  @Column({ type: 'decimal', precision: 12, scale: 2, nullable: true })
  actualFare: number;

  @Column({ type: 'decimal', precision: 8, scale: 2, nullable: true })
  distanceKm: number;

  @Column({ nullable: true })
  durationMin: number;

  @Column({ type: 'decimal', precision: 4, scale: 2, default: 1.0 })
  surgeMultiplier: number;

  @Column({ nullable: true })
  paymentMethod: string;

  @Column({ type: 'text', nullable: true })
  notes: string;

  @Column({ type: 'timestamp', nullable: true })
  matchedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  startedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  completedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  cancelledAt: Date;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
