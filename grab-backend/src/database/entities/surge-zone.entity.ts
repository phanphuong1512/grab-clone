import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

@Entity('surge_zones')
export class SurgeZone {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  name: string;

  @Column({
    type: 'geography',
    spatialFeatureType: 'Polygon',
    srid: 4326,
  })
  polygon: string;

  @Column({ type: 'decimal', precision: 4, scale: 2 })
  multiplier: number;

  @Column({ default: true })
  isActive: boolean;

  @Column({ type: 'time', nullable: true })
  timeStart: string;

  @Column({ type: 'time', nullable: true })
  timeEnd: string;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
