import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { FoodOrder } from './food-order.entity';
import { MenuItem } from './menu-item.entity';

@Entity('food_order_items')
export class FoodOrderItem {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  orderId: string;

  @ManyToOne(() => FoodOrder)
  @JoinColumn({ name: 'orderId' })
  order: FoodOrder;

  @Column()
  menuItemId: string;

  @ManyToOne(() => MenuItem)
  @JoinColumn({ name: 'menuItemId' })
  menuItem: MenuItem;

  @Column()
  name: string;

  @Column({ type: 'int', default: 1 })
  quantity: number;

  @Column({ type: 'decimal', precision: 12, scale: 2 })
  unitPrice: number;

  @Column({ type: 'jsonb', nullable: true })
  variantSelections: Record<string, unknown>;

  @Column({ type: 'text', nullable: true })
  specialInstructions: string;

  @Column({ type: 'decimal', precision: 12, scale: 2 })
  subtotal: number;
}
