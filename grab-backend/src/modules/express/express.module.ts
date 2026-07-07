import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ExpressController } from './express.controller';
import { ExpressService } from './express.service';
import { ExpressOrder } from '../../database/entities/express-order.entity';

@Module({
  imports: [TypeOrmModule.forFeature([ExpressOrder])],
  controllers: [ExpressController],
  providers: [ExpressService],
  exports: [ExpressService],
})
export class ExpressModule {}
