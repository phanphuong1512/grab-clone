import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { User } from './user.entity';

export enum RewardPointType {
  EARN = 'earn',
  REDEEM = 'redeem',
  EXPIRE = 'expire',
}

@Entity('rewards_points')
export class RewardsPoint {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  userId: string;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'userId' })
  user: User;

  @Column({ type: 'int' })
  points: number;

  @Column({ type: 'enum', enum: RewardPointType })
  type: RewardPointType;

  @Column({ type: 'uuid' })
  referenceId: string;

  @Column()
  referenceType: string;

  @Column({ type: 'timestamp', nullable: true })
  expiresAt: Date;

  @CreateDateColumn()
  createdAt: Date;
}
