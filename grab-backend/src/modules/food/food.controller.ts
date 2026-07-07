import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { FoodService } from './food.service';
import { MenuService } from './menu.service';
import { FoodOrderService } from './food-order.service';
import { RestaurantQueryDto } from './dto/restaurant-query.dto';
import { PlaceFoodOrderDto } from './dto/place-food-order.dto';
import { OrderHistoryQueryDto } from './dto/order-history-query.dto';
import { CreateMenuCategoryDto } from './dto/create-menu-category.dto';
import { CreateMenuItemDto } from './dto/create-menu-item.dto';
import { CreateMenuItemVariantDto } from './dto/create-menu-item-variant.dto';
import { FoodOrderResponseDto } from './dto/food-order-response.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@ApiTags('Food')
@Controller('food')
export class FoodController {
  constructor(
    private readonly foodService: FoodService,
    private readonly menuService: MenuService,
    private readonly foodOrderService: FoodOrderService,
  ) {}

  @Get('restaurants')
  @ApiOperation({ summary: 'List restaurants with geo, filters, search, pagination' })
  @ApiResponse({ status: 200, description: 'Paginated list of restaurants' })
  async getRestaurants(@Query() query: RestaurantQueryDto) {
    return this.foodService.getRestaurants(query);
  }

  @Get('restaurants/:id')
  @ApiOperation({ summary: 'Get restaurant detail' })
  @ApiResponse({ status: 200, description: 'Restaurant details' })
  @ApiResponse({ status: 404, description: 'Restaurant not found' })
  async getRestaurant(@Param('id') id: string) {
    return this.foodService.getRestaurant(id);
  }

  @Get('restaurants/:id/menu')
  @ApiOperation({ summary: 'Get full menu for a restaurant' })
  @ApiResponse({ status: 200, description: 'Full menu with categories, items, and variants' })
  @ApiResponse({ status: 404, description: 'Menu not found' })
  async getRestaurantMenu(@Param('id') merchantId: string) {
    return this.menuService.getMenu(merchantId);
  }

  @Post('restaurants/:id/categories')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a menu category' })
  @ApiResponse({ status: 201, description: 'Category created' })
  async createCategory(
    @Param('id') merchantId: string,
    @Body() dto: CreateMenuCategoryDto,
  ) {
    return this.menuService.createCategory(merchantId, dto);
  }

  @Put('categories/:categoryId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update a menu category' })
  @ApiResponse({ status: 200, description: 'Category updated' })
  async updateCategory(
    @Param('categoryId') categoryId: string,
    @Body() dto: Partial<CreateMenuCategoryDto>,
  ) {
    return this.menuService.updateCategory(categoryId, dto);
  }

  @Delete('categories/:categoryId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete a menu category' })
  @ApiResponse({ status: 200, description: 'Category deleted' })
  async deleteCategory(@Param('categoryId') categoryId: string) {
    return this.menuService.deleteCategory(categoryId);
  }

  @Post('categories/:categoryId/items')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a menu item' })
  @ApiResponse({ status: 201, description: 'Item created' })
  async createItem(
    @Param('categoryId') categoryId: string,
    @Body() dto: CreateMenuItemDto,
  ) {
    return this.menuService.createItem(categoryId, dto);
  }

  @Put('items/:itemId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update a menu item' })
  @ApiResponse({ status: 200, description: 'Item updated' })
  async updateItem(
    @Param('itemId') itemId: string,
    @Body() dto: Partial<CreateMenuItemDto>,
  ) {
    return this.menuService.updateItem(itemId, dto);
  }

  @Delete('items/:itemId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete a menu item' })
  @ApiResponse({ status: 200, description: 'Item deleted' })
  async deleteItem(@Param('itemId') itemId: string) {
    return this.menuService.deleteItem(itemId);
  }

  @Post('items/:itemId/variants')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a menu item variant' })
  @ApiResponse({ status: 201, description: 'Variant created' })
  async createVariant(
    @Param('itemId') itemId: string,
    @Body() dto: CreateMenuItemVariantDto,
  ) {
    return this.menuService.createVariant(itemId, dto);
  }

  @Put('variants/:variantId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update a menu item variant' })
  @ApiResponse({ status: 200, description: 'Variant updated' })
  async updateVariant(
    @Param('variantId') variantId: string,
    @Body() dto: Partial<CreateMenuItemVariantDto>,
  ) {
    return this.menuService.updateVariant(variantId, dto);
  }

  @Post('items/:itemId/toggle-availability')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Toggle menu item availability' })
  @ApiResponse({ status: 200, description: 'Availability toggled' })
  async toggleAvailability(@Param('itemId') itemId: string) {
    return this.menuService.toggleAvailability(itemId);
  }

  @Post('orders')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Place a food order' })
  @ApiResponse({ status: 201, description: 'Order placed', type: FoodOrderResponseDto })
  async placeOrder(
    @CurrentUser() user: { userId: string },
    @Body() dto: PlaceFoodOrderDto,
  ) {
    return this.foodOrderService.placeOrder(user.userId, dto);
  }

  @Get('orders/history')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get order history' })
  @ApiResponse({ status: 200, description: 'Paginated order history' })
  async getHistory(
    @CurrentUser() user: { userId: string },
    @Query() query: OrderHistoryQueryDto,
  ) {
    return this.foodOrderService.getHistory(user.userId, query);
  }

  @Get('orders/:id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get order detail' })
  @ApiResponse({ status: 200, description: 'Order details with items', type: FoodOrderResponseDto })
  @ApiResponse({ status: 404, description: 'Order not found' })
  async getOrder(@Param('id') orderId: string) {
    return this.foodOrderService.getOrder(orderId);
  }

  @Post('orders/:id/confirm')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Merchant confirms order' })
  @ApiResponse({ status: 200, description: 'Order confirmed', type: FoodOrderResponseDto })
  async confirmOrder(
    @Param('id') orderId: string,
    @CurrentUser() user: { userId: string },
  ) {
    return this.foodOrderService.confirmOrder(orderId, user.userId);
  }

  @Post('orders/:id/ready')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mark order as ready for pickup' })
  @ApiResponse({ status: 200, description: 'Order ready', type: FoodOrderResponseDto })
  async markReady(
    @Param('id') orderId: string,
    @CurrentUser() user: { userId: string },
  ) {
    return this.foodOrderService.markReady(orderId, user.userId);
  }

  @Post('orders/:id/pickup')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delivery partner picks up order' })
  @ApiResponse({ status: 200, description: 'Order picked up', type: FoodOrderResponseDto })
  async pickupOrder(
    @Param('id') orderId: string,
    @CurrentUser() user: { userId: string },
  ) {
    return this.foodOrderService.pickupOrder(orderId, user.userId);
  }

  @Post('orders/:id/deliver')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mark order as delivered' })
  @ApiResponse({ status: 200, description: 'Order delivered', type: FoodOrderResponseDto })
  async deliverOrder(
    @Param('id') orderId: string,
    @CurrentUser() user: { userId: string },
    @Body('photoUrl') photoUrl?: string,
  ) {
    return this.foodOrderService.deliverOrder(orderId, user.userId, photoUrl);
  }

  @Post('orders/:id/cancel')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Cancel an order' })
  @ApiResponse({ status: 200, description: 'Order cancelled', type: FoodOrderResponseDto })
  async cancelOrder(
    @Param('id') orderId: string,
    @CurrentUser() user: { userId: string },
    @Body('reason') reason: string,
  ) {
    return this.foodOrderService.cancelOrder(orderId, user.userId, reason);
  }
}
