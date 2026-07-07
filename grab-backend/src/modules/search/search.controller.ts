import {
  Controller,
  Get,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { SearchService } from './search.service';
import { SearchFiltersDto } from './dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';

@ApiTags('search')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('search')
export class SearchController {
  constructor(private readonly searchService: SearchService) {}

  @Get('restaurants')
  @ApiOperation({ summary: 'Search restaurants' })
  @ApiResponse({ status: 200, description: 'Paginated restaurant results' })
  async searchRestaurants(@Query() filters: SearchFiltersDto) {
    return this.searchService.searchRestaurants(filters);
  }

  @Get('stores')
  @ApiOperation({ summary: 'Search stores' })
  @ApiResponse({ status: 200, description: 'Paginated store results' })
  async searchStores(@Query() filters: SearchFiltersDto) {
    return this.searchService.searchStores(filters);
  }

  @Get('hotels')
  @ApiOperation({ summary: 'Search hotels' })
  @ApiResponse({ status: 200, description: 'Paginated hotel results' })
  async searchHotels(@Query() filters: SearchFiltersDto) {
    return this.searchService.searchHotels(filters);
  }

  @Get('products')
  @ApiOperation({ summary: 'Search products within a store' })
  @ApiResponse({ status: 200, description: 'Paginated product results' })
  async searchProducts(
    @Query('query') query: string,
    @Query('storeId') storeId: string,
    @Query() filters: SearchFiltersDto,
  ) {
    return this.searchService.searchProducts(query, storeId, filters);
  }
}
