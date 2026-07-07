import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { User } from './user.entity';

export enum RatingTargetType {
  DRIVER = 'driver',
  DELIVERY_PARTNER = 'delivery_partner',
  MERCHANT = 'merchant',
  HOTEL = 'hotel',
}

export enum RatingOrderType {
  RIDE = 'ride',
  FOOD = 'food',
  EXPRESS = 'express',
  MART = 'mart',
  HOTEL = 'hotel',
}

@Entity('ratings')
export class Rating {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  userId: string;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'userId' })
  user: User;

  @Column({ type: 'enum', enum: RatingTargetType })
  targetType: RatingTargetType;

  @Column({ type: 'uuid' })
  targetId: string;

  @Column({ type: 'uuid', nullable: true })
  orderId: string;

  @Column({ type: 'enum', enum: RatingOrderType, nullable: true })
  orderType: RatingOrderType;

  @Column({ type: 'int' })
  score: number;

  @Column({ type: 'text', nullable: true })
  comment: string;

  @Column({ type: 'jsonb', default: '[]' })
  photos: string[];

  @Column({ default: false })
  isFlagged: boolean;

  @CreateDateColumn()
  createdAt: Date;
}
