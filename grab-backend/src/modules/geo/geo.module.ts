import { Module, Global } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { GeoService } from './geo.service';
import { ServiceZone } from '../../database/entities/service-zone.entity';

@Global()
@Module({
  imports: [TypeOrmModule.forFeature([ServiceZone])],
  providers: [GeoService],
  exports: [GeoService],
})
export class GeoModule {}
