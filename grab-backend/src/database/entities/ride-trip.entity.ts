import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  OneToOne,
  JoinColumn,
} from 'typeorm';
import { RideRequest } from './ride-request.entity';

export enum PaymentStatus {
  PENDING = 'pending',
  PAID = 'paid',
  REFUNDED = 'refunded',
}

@Entity('ride_trips')
export class RideTrip {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  rideRequestId: string;

  @OneToOne(() => RideRequest)
  @JoinColumn({ name: 'rideRequestId' })
  rideRequest: RideRequest;

  @Column()
  customerId: string;

  @Column()
  driverId: string;

  @Column({
    type: 'geography',
    spatialFeatureType: 'LineString',
    srid: 4326,
    nullable: true,
  })
  route: string;

  @Column({ type: 'jsonb' })
  fareBreakdown: {
    baseFare: number;
    distanceCharge: number;
    timeCharge: number;
    surgeCharge: number;
    tolls: number;
    discount: number;
  };

  @Column({ type: 'decimal', precision: 12, scale: 2 })
  totalFare: number;

  @Column({
    type: 'enum',
    enum: PaymentStatus,
    default: PaymentStatus.PENDING,
  })
  paymentStatus: PaymentStatus;

  @CreateDateColumn()
  createdAt: Date;
}
