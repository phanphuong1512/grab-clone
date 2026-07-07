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

export enum ExpressOrderStatus {
  REQUESTED = 'requested',
  ASSIGNED = 'assigned',
  PICKED_UP = 'picked_up',
  IN_TRANSIT = 'in_transit',
  DELIVERED = 'delivered',
  CANCELLED = 'cancelled',
}

export enum ParcelType {
  DOCUMENT = 'document',
  SMALL = 'small',
  MEDIUM = 'medium',
  LARGE = 'large',
  FRAGILE = 'fragile',
}

export enum ExpressPaymentMethod {
  CASH = 'cash',
  CARD = 'card',
  WALLET = 'wallet',
}

export enum ExpressPaymentStatus {
  PENDING = 'pending',
  PAID = 'paid',
  FAILED = 'failed',
  REFUNDED = 'refunded',
}

@Entity('express_orders')
export class ExpressOrder {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  customerId: string;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'customerId' })
  customer: User;

  @Column({ nullable: true })
  deliveryPartnerId: string;

  @ManyToOne(() => Driver, { nullable: true })
  @JoinColumn({ name: 'deliveryPartnerId' })
  deliveryPartner: Driver;

  @Column({
    type: 'enum',
    enum: ExpressOrderStatus,
    default: ExpressOrderStatus.REQUESTED,
  })
  status: ExpressOrderStatus;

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

  @Column({ type: 'enum', enum: ParcelType })
  parcelType: ParcelType;

  @Column({ type: 'decimal', precision: 8, scale: 2 })
  parcelWeight: number;

  @Column({ type: 'text', nullable: true })
  parcelDescription: string;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  estimatedPrice: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  actualPrice: number;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  deliveryFee: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  insuranceAmount: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  codAmount: number;

  @Column()
  recipientName: string;

  @Column()
  recipientPhone: string;

  @Column({ type: 'enum', enum: ExpressPaymentMethod })
  paymentMethod: ExpressPaymentMethod;

  @Column({
    type: 'enum',
    enum: ExpressPaymentStatus,
    default: ExpressPaymentStatus.PENDING,
  })
  paymentStatus: ExpressPaymentStatus;

  @Column({ nullable: true })
  photoProofUrl: string;

  @Column({ nullable: true })
  signatureUrl: string;

  @Column({ type: 'timestamp', nullable: true })
  assignedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  pickedUpAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  inTransitAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  deliveredAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  cancelledAt: Date;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
