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
import { Store } from './store.entity';
import { Driver } from './driver.entity';

export enum MartOrderStatus {
  PENDING = 'pending',
  CONFIRMED = 'confirmed',
  PICKING = 'picking',
  READY = 'ready',
  OUT_FOR_DELIVERY = 'out_for_delivery',
  DELIVERED = 'delivered',
  CANCELLED = 'cancelled',
}

export enum SubstitutionPreference {
  ALLOW = 'allow',
  CONTACT = 'contact',
  REJECT = 'reject',
}

@Entity('mart_orders')
export class MartOrder {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  customerId: string;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'customerId' })
  customer: User;

  @Column()
  storeId: string;

  @ManyToOne(() => Store)
  @JoinColumn({ name: 'storeId' })
  store: Store;

  @Column({ nullable: true })
  deliveryPartnerId: string;

  @ManyToOne(() => Driver)
  @JoinColumn({ name: 'deliveryPartnerId' })
  deliveryPartner: Driver;

  @Column({ type: 'enum', enum: MartOrderStatus, default: MartOrderStatus.PENDING })
  status: MartOrderStatus;

  @Column({ nullable: true })
  deliveryAddress: string;

  @Column({
    type: 'geography',
    spatialFeatureType: 'Point',
    srid: 4326,
    nullable: true,
  })
  deliveryLocation: any;

  @Column({ type: 'jsonb', nullable: true })
  deliverySlot: { startTime: string; endTime: string };

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  subtotal: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  deliveryFee: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  platformFee: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  discount: number;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  total: number;

  @Column({ nullable: true })
  paymentMethod: string;

  @Column({ default: 'pending' })
  paymentStatus: string;

  @Column({ type: 'enum', enum: SubstitutionPreference, default: SubstitutionPreference.ALLOW })
  substitutionPreference: SubstitutionPreference;

  @Column({ type: 'timestamp', nullable: true })
  confirmedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  readyAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  deliveredAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  cancelledAt: Date;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
