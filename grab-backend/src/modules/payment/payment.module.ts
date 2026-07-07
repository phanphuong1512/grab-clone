import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { BullModule } from '@nestjs/bullmq';
import { PaymentController } from './payment.controller';
import { WalletService } from './wallet.service';
import { PaymentService } from './payment.service';
import { PayoutService } from './payout.service';
import { Wallet } from '../../database/entities/wallet.entity';
import { WalletTransaction } from '../../database/entities/wallet-transaction.entity';
import { Payment } from '../../database/entities/payment.entity';
import { PaymentMethod } from '../../database/entities/payment-method.entity';
import { Payout } from '../../database/entities/payout.entity';

const PAYMENT_QUEUE = 'payment-processing';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      Wallet,
      WalletTransaction,
      Payment,
      PaymentMethod,
      Payout,
    ]),
    BullModule.registerQueue({
      name: PAYMENT_QUEUE,
    }),
  ],
  controllers: [PaymentController],
  providers: [WalletService, PaymentService, PayoutService],
  exports: [WalletService, PaymentService, PayoutService],
})
export class PaymentModule {}
