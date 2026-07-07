import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { DashboardService } from './dashboard.service';
import { ReportsService } from './reports.service';
import { User } from '../../database/entities/user.entity';
import { Merchant } from '../../database/entities/merchant.entity';
import { Driver } from '../../database/entities/driver.entity';
import { SupportTicket } from '../../database/entities/support-ticket.entity';
import { AuditLog } from '../../database/entities/audit-log.entity';
import { FoodOrder } from '../../database/entities/food-order.entity';
import { ExpressOrder } from '../../database/entities/express-order.entity';
import { MartOrder } from '../../database/entities/mart-order.entity';
import { HotelBooking } from '../../database/entities/hotel-booking.entity';
import { RideRequest } from '../../database/entities/ride-request.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      User,
      Merchant,
      Driver,
      SupportTicket,
      AuditLog,
      FoodOrder,
      ExpressOrder,
      MartOrder,
      HotelBooking,
      RideRequest,
    ]),
  ],
  controllers: [AdminController],
  providers: [AdminService, DashboardService, ReportsService],
  exports: [AdminService, DashboardService, ReportsService],
})
export class AdminModule {}
