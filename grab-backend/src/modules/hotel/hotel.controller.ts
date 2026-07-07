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
  ParseUUIDPipe,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
  ApiParam,
  ApiQuery,
} from '@nestjs/swagger';
import { HotelService, HotelSearchResult } from './hotel.service';
import { BookingService, BookingHistoryResult } from './booking.service';
import { SearchHotelsDto } from './dto/search-hotels.dto';
import { CreateBookingDto } from './dto/create-booking.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { HotelRoom } from '../../database/entities/hotel-room.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { Merchant } from '../../database/entities/merchant.entity';
import { BookingStatus } from '../../database/entities/hotel-booking.entity';

@ApiTags('Hotels')
@Controller('hotels')
export class HotelController {
  constructor(
    private readonly hotelService: HotelService,
    private readonly bookingService: BookingService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'Search hotels' })
  @ApiResponse({ status: 200, description: 'List of hotels matching criteria' })
  async searchHotels(@Query() filters: SearchHotelsDto): Promise<HotelSearchResult> {
    return this.hotelService.searchHotels(filters);
  }

  @Get('bookings/history')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get booking history' })
  @ApiResponse({ status: 200, description: 'Booking history' })
  @ApiQuery({ name: 'status', required: false, enum: BookingStatus })
  @ApiQuery({ name: 'page', required: false })
  @ApiQuery({ name: 'limit', required: false })
  async getHistory(
    @CurrentUser() user: { userId: string },
    @Query('status') status?: BookingStatus,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ): Promise<BookingHistoryResult> {
    return this.bookingService.getHistory(user.userId, { status, page, limit });
  }

  @Get('bookings/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get booking details' })
  @ApiResponse({ status: 200, description: 'Booking details', type: HotelBooking })
  @ApiParam({ name: 'id', description: 'Booking ID' })
  async getBooking(@Param('id', ParseUUIDPipe) id: string): Promise<HotelBooking> {
    return this.bookingService.getBooking(id);
  }

  @Put('bookings/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Modify a booking' })
  @ApiResponse({ status: 200, description: 'Booking modified', type: HotelBooking })
  @ApiParam({ name: 'id', description: 'Booking ID' })
  async modifyBooking(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: Partial<CreateBookingDto>,
  ): Promise<HotelBooking> {
    return this.bookingService.modifyBooking(id, dto);
  }

  @Delete('bookings/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Cancel a booking' })
  @ApiResponse({ status: 200, description: 'Booking cancelled', type: HotelBooking })
  @ApiParam({ name: 'id', description: 'Booking ID' })
  async cancelBooking(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: { userId: string },
  ): Promise<HotelBooking> {
    return this.bookingService.cancelBooking(id, user.userId);
  }

  @Post('bookings')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Create a hotel booking' })
  @ApiResponse({ status: 201, description: 'Booking created', type: HotelBooking })
  async createBooking(
    @CurrentUser() user: { userId: string },
    @Body() dto: CreateBookingDto,
  ): Promise<HotelBooking> {
    return this.bookingService.createBooking(user.userId, dto);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get hotel details' })
  @ApiResponse({ status: 200, description: 'Hotel details', type: Merchant })
  @ApiParam({ name: 'id', description: 'Hotel ID' })
  async getHotel(@Param('id', ParseUUIDPipe) id: string): Promise<Merchant> {
    return this.hotelService.getHotel(id);
  }

  @Get(':id/rooms')
  @ApiOperation({ summary: 'Get available rooms for a hotel' })
  @ApiResponse({ status: 200, description: 'List of available rooms', type: [HotelRoom] })
  @ApiParam({ name: 'id', description: 'Hotel ID' })
  @ApiQuery({ name: 'checkIn', description: 'Check-in date (YYYY-MM-DD)' })
  @ApiQuery({ name: 'checkOut', description: 'Check-out date (YYYY-MM-DD)' })
  @ApiQuery({ name: 'guests', required: false, description: 'Number of guests' })
  async getAvailableRooms(
    @Param('id', ParseUUIDPipe) id: string,
    @Query('checkIn') checkIn: string,
    @Query('checkOut') checkOut: string,
    @Query('guests') guests?: number,
  ): Promise<HotelRoom[]> {
    return this.hotelService.getAvailableRooms(id, checkIn, checkOut, guests);
  }
}
