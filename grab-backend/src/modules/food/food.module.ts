import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { FoodController } from './food.controller';
import { FoodService } from './food.service';
import { MenuService } from './menu.service';
import { FoodOrderService } from './food-order.service';
import { Merchant } from '../../database/entities/merchant.entity';
import { Menu } from '../../database/entities/menu.entity';
import { MenuCategory } from '../../database/entities/menu-category.entity';
import { MenuItem } from '../../database/entities/menu-item.entity';
import { MenuItemVariant } from '../../database/entities/menu-item-variant.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { FoodOrderItem } from '../../database/entities/food-order-item.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      Merchant,
      Menu,
      MenuCategory,
      MenuItem,
      MenuItemVariant,
      FoodOrder,
      FoodOrderItem,
    ]),
  ],
  controllers: [FoodController],
  providers: [FoodService, MenuService, FoodOrderService],
  exports: [FoodService, MenuService, FoodOrderService],
})
export class FoodModule {}
