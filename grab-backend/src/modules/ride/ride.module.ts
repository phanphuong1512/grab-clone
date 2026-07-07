import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { RideRequest } from '../../database/entities/ride-request.entity';
import { RideTrip } from '../../database/entities/ride-trip.entity';
import { SurgeZone } from '../../database/entities/surge-zone.entity';
import { Driver } from '../../database/entities/driver.entity';
import { RideController } from './ride.controller';
import { RideService } from './ride.service';
import { RideMatchingService } from './ride-matching.service';
import { SurgePricingService } from './surge-pricing.service';
import { WebsocketModule } from '../../websocket/websocket.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([RideRequest, RideTrip, SurgeZone, Driver]),
    WebsocketModule,
  ],
  controllers: [RideController],
  providers: [RideService, RideMatchingService, SurgePricingService],
  exports: [RideService],
})
export class RideModule {}
