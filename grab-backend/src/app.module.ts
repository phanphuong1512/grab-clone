import { Module } from '@nestjs/common';
import { AppConfigModule } from './config/config.module';
import { DatabaseModule } from './database/database.module';
import { RedisModule } from './redis/redis.module';
import { AuthModule } from './modules/auth/auth.module';
import { UserModule } from './modules/user/user.module';
import { WebsocketModule } from './websocket/websocket.module';
import { ExpressModule } from './modules/express/express.module';
import { PaymentModule } from './modules/payment/payment.module';
import { FoodModule } from './modules/food/food.module';
import { HotelModule } from './modules/hotel/hotel.module';
import { RideModule } from './modules/ride/ride.module';
import { NotificationModule } from './modules/notification/notification.module';
import { ChatModule } from './modules/chat/chat.module';
import { RatingModule } from './modules/rating/rating.module';
import { PromotionModule } from './modules/promotion/promotion.module';
import { SearchModule } from './modules/search/search.module';
import { GeoModule } from './modules/geo/geo.module';
import { MartModule } from './modules/mart/mart.module';
import { AdminModule } from './modules/admin/admin.module';

@Module({
  imports: [
    AppConfigModule,
    DatabaseModule,
    RedisModule,
    AuthModule,
    UserModule,
    WebsocketModule,
    ExpressModule,
    PaymentModule,
    FoodModule,
    HotelModule,
    RideModule,
    NotificationModule,
    ChatModule,
    RatingModule,
    PromotionModule,
    SearchModule,
    GeoModule,
    MartModule,
    AdminModule,
  ],
})
export class AppModule {}
