import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { MartOrder } from './mart-order.entity';
import { Product } from './product.entity';

@Entity('mart_order_items')
export class MartOrderItem {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  orderId: string;

  @ManyToOne(() => MartOrder, (order) => order.id)
  @JoinColumn({ name: 'orderId' })
  order: MartOrder;

  @Column()
  productId: string;

  @ManyToOne(() => Product)
  @JoinColumn({ name: 'productId' })
  product: Product;

  @Column()
  name: string;

  @Column({ type: 'int', default: 1 })
  quantity: number;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  unitPrice: number;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  subtotal: number;

  @Column({ type: 'jsonb', nullable: true })
  substitution: {
    originalProductId: string;
    substituteProductId: string;
    reason: string;
  };

  @CreateDateColumn()
  createdAt: Date;
}
