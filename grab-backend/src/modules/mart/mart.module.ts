import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { MartController } from './mart.controller';
import { StoreService } from './store.service';
import { ProductService } from './product.service';
import { MartOrderService } from './mart-order.service';
import { Store } from '../../database/entities/store.entity';
import { ProductCategory } from '../../database/entities/product-category.entity';
import { Product } from '../../database/entities/product.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { MartOrderItem } from '../../database/entities/mart-order-item.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([Store, ProductCategory, Product, MartOrder, MartOrderItem]),
  ],
  controllers: [MartController],
  providers: [StoreService, ProductService, MartOrderService],
  exports: [StoreService, ProductService, MartOrderService],
})
export class MartModule {}
