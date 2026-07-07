import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
  Request,
  ParseUUIDPipe,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { StoreService } from './store.service';
import { ProductService } from './product.service';
import { MartOrderService } from './mart-order.service';
import { StoreQueryDto } from './dto/store-query.dto';
import { PlaceMartOrderDto } from './dto/place-mart-order.dto';
import { CreateProductDto } from './dto/create-product.dto';

@ApiTags('Mart')
@Controller('mart')
export class MartController {
  constructor(
    private readonly storeService: StoreService,
    private readonly productService: ProductService,
    private readonly orderService: MartOrderService,
  ) {}

  @Get('stores')
  @ApiOperation({ summary: 'List stores' })
  async getStores(@Query() query: StoreQueryDto) {
    return this.storeService.getStores(query);
  }

  @Get('stores/:id')
  @ApiOperation({ summary: 'Get store details' })
  async getStore(@Param('id', ParseUUIDPipe) id: string) {
    return this.storeService.getStore(id);
  }

  @Get('stores/:id/products')
  @ApiOperation({ summary: 'Get store products' })
  async getStoreProducts(
    @Param('id', ParseUUIDPipe) id: string,
    @Query('category') category?: string,
  ) {
    return this.storeService.getStoreProducts(id, category);
  }

  @Post('stores/:id/products')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Add product to store' })
  async createProduct(
    @Param('id', ParseUUIDPipe) storeId: string,
    @Body() dto: CreateProductDto,
  ) {
    return this.productService.create(storeId, dto);
  }

  @Post('orders')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Place a mart order' })
  async placeOrder(@Request() req: any, @Body() dto: PlaceMartOrderDto) {
    return this.orderService.placeOrder(req.user.id, dto);
  }

  @Get('orders/:id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get order details' })
  async getOrder(@Param('id', ParseUUIDPipe) id: string) {
    return this.orderService.getOrder(id);
  }

  @Post('orders/:id/process')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Store starts picking order' })
  async processOrder(
    @Param('id', ParseUUIDPipe) id: string,
    @Body('storeId') storeId: string,
  ) {
    return this.orderService.processOrder(id, storeId);
  }

  @Post('orders/:id/ready')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mark order as ready' })
  async markReady(
    @Param('id', ParseUUIDPipe) id: string,
    @Body('storeId') storeId: string,
  ) {
    return this.orderService.markReady(id, storeId);
  }

  @Post('orders/:id/deliver')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mark order as delivered' })
  async deliverOrder(
    @Param('id', ParseUUIDPipe) id: string,
    @Body('deliveryPartnerId') deliveryPartnerId: string,
  ) {
    return this.orderService.deliverOrder(id, deliveryPartnerId);
  }

  @Post('orders/:id/cancel')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Cancel order' })
  async cancelOrder(
    @Param('id', ParseUUIDPipe) id: string,
    @Request() req: any,
    @Body('reason') reason?: string,
  ) {
    return this.orderService.cancelOrder(id, req.user.id, reason);
  }

  @Get('orders/history')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get order history' })
  async getHistory(
    @Request() req: any,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    return this.orderService.getHistory(req.user.id, page, limit);
  }
}
