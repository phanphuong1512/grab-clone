import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { HotelController } from './hotel.controller';
import { HotelService } from './hotel.service';
import { BookingService } from './booking.service';
import { Merchant } from '../../database/entities/merchant.entity';
import { HotelRoom } from '../../database/entities/hotel-room.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Merchant, HotelRoom, HotelBooking])],
  controllers: [HotelController],
  providers: [HotelService, BookingService],
  exports: [HotelService, BookingService],
})
export class HotelModule {}
