import {
  Controller,
  Get,
  Post,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
} from '@nestjs/swagger';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { WalletService } from './wallet.service';
import { PaymentService } from './payment.service';
import { PayoutService } from './payout.service';
import { TopUpDto } from './dto/top-up.dto';
import { TransferDto } from './dto/transfer.dto';
import { ProcessPaymentDto } from './dto/process-payment.dto';
import { CreatePaymentMethodDto } from './dto/create-payment-method.dto';
import { PaymentResponseDto } from './dto/payment-response.dto';
import { TransactionFilterDto } from './dto/transaction-filter.dto';
import { Wallet } from '../../database/entities/wallet.entity';
import { WalletTransaction } from '../../database/entities/wallet-transaction.entity';
import { PaymentMethod } from '../../database/entities/payment-method.entity';
import { PaymentMethodEnum, PaymentStatus } from './enums';

@ApiTags('Payments')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('payments')
export class PaymentController {
  constructor(
    private readonly walletService: WalletService,
    private readonly paymentService: PaymentService,
    private readonly payoutService: PayoutService,
  ) {}

  @Post('topup')
  @ApiOperation({ summary: 'Add funds to wallet' })
  @ApiResponse({ status: 201, description: 'Funds added successfully' })
  async topUp(
    @CurrentUser() user: { userId: string },
    @Body() topUpDto: TopUpDto,
  ): Promise<{ wallet: Wallet; transaction: WalletTransaction }> {
    return this.walletService.topUp(
      user.userId,
      topUpDto.amount,
      topUpDto.currency,
      topUpDto.referenceId,
    );
  }

  @Get('wallet')
  @ApiOperation({ summary: 'Get wallet balance' })
  @ApiResponse({ status: 200, description: 'Wallet balance', type: Wallet })
  async getBalance(@CurrentUser() user: { userId: string }): Promise<Wallet> {
    return this.walletService.getBalance(user.userId);
  }

  @Get('wallet/transactions')
  @ApiOperation({ summary: 'Get transaction history' })
  @ApiResponse({ status: 200, description: 'Transaction list' })
  async getTransactions(
    @CurrentUser() user: { userId: string },
    @Query() filters: TransactionFilterDto,
  ): Promise<{ transactions: WalletTransaction[]; total: number }> {
    return this.walletService.getTransactions(user.userId, filters);
  }

  @Post('transfer')
  @ApiOperation({ summary: 'Transfer funds to another user' })
  @ApiResponse({ status: 201, description: 'Transfer successful' })
  async transfer(
    @CurrentUser() user: { userId: string },
    @Body() transferDto: TransferDto,
  ): Promise<{ fromTransaction: WalletTransaction; toTransaction: WalletTransaction }> {
    return this.walletService.transfer(
      user.userId,
      transferDto.toUserId,
      transferDto.amount,
      transferDto.description,
    );
  }

  @Get('methods')
  @ApiOperation({ summary: 'List payment methods' })
  @ApiResponse({ status: 200, description: 'Payment methods list', type: [PaymentMethod] })
  async listMethods(
    @CurrentUser() user: { userId: string },
  ): Promise<PaymentMethod[]> {
    return this.paymentService.listPaymentMethods(user.userId);
  }

  @Post('methods')
  @ApiOperation({ summary: 'Add a payment method' })
  @ApiResponse({ status: 201, description: 'Payment method added', type: PaymentMethod })
  async addMethod(
    @CurrentUser() user: { userId: string },
    @Body() dto: CreatePaymentMethodDto,
  ): Promise<PaymentMethod> {
    return this.paymentService.createPaymentMethod(user.userId, dto);
  }

  @Delete('methods/:id')
  @ApiOperation({ summary: 'Remove a payment method' })
  @ApiResponse({ status: 200, description: 'Payment method removed' })
  async removeMethod(
    @CurrentUser() user: { userId: string },
    @Param('id') methodId: string,
  ): Promise<void> {
    return this.paymentService.deletePaymentMethod(user.userId, methodId);
  }

  @Post('process')
  @ApiOperation({ summary: 'Process a payment for an order' })
  @ApiResponse({ status: 201, description: 'Payment processed', type: PaymentResponseDto })
  async processPayment(
    @CurrentUser() user: { userId: string },
    @Body() dto: ProcessPaymentDto,
  ): Promise<PaymentResponseDto> {
    const payment = await this.paymentService.createPayment(
      dto.orderType,
      dto.orderId,
      dto.amount,
      dto.method,
      dto.metadata,
    );

    if (dto.method === PaymentMethodEnum.WALLET) {
      await this.walletService.processPayment(
        user.userId,
        dto.amount,
        dto.orderId,
        dto.orderType,
      );
      await this.paymentService.updateStatus(
        payment.id,
        PaymentStatus.COMPLETED,
      );
    }

    return this.paymentService.getByOrder(dto.orderType, dto.orderId);
  }
}
