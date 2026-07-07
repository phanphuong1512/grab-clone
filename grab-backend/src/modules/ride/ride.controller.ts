import {
  Controller,
  Get,
  Post,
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
  ApiQuery,
} from '@nestjs/swagger';
import { RideService } from './ride.service';
import { CreateRideRequestDto } from './dto/create-ride-request.dto';
import { FareEstimateDto } from './dto/fare-estimate.dto';
import { RideResponseDto } from './dto/ride-response.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@ApiTags('Rides')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('rides')
export class RideController {
  constructor(private readonly rideService: RideService) {}

  @Post('request')
  @ApiOperation({ summary: 'Create a ride request' })
  @ApiResponse({ status: 201, description: 'Ride request created', type: RideResponseDto })
  async createRequest(
    @CurrentUser() user: { userId: string },
    @Body() dto: CreateRideRequestDto,
  ): Promise<RideResponseDto> {
    return this.rideService.createRequest(user.userId, dto);
  }

  @Get('estimate')
  @ApiOperation({ summary: 'Get fare estimate' })
  @ApiResponse({ status: 200, description: 'Fare estimate', type: FareEstimateDto })
  async estimateFare(
    @Body() dto: CreateRideRequestDto,
  ): Promise<FareEstimateDto> {
    return this.rideService.estimateFare(dto);
  }

  @Get('history')
  @ApiOperation({ summary: 'Get ride history' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiResponse({ status: 200, description: 'Ride history' })
  async getHistory(
    @CurrentUser() user: { userId: string; role: string },
    @Query('page') page: string = '1',
    @Query('limit') limit: string = '20',
  ): Promise<{ data: RideResponseDto[]; total: number }> {
    return this.rideService.getHistory(
      user.userId,
      user.role,
      parseInt(page, 10),
      parseInt(limit, 10),
    );
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get ride details' })
  @ApiResponse({ status: 200, description: 'Ride details', type: RideResponseDto })
  async getRequest(@Param('id') id: string): Promise<RideResponseDto> {
    return this.rideService.getRequest(id);
  }

  @Post(':id/accept')
  @ApiOperation({ summary: 'Driver accepts a ride' })
  @ApiResponse({ status: 200, description: 'Ride accepted', type: RideResponseDto })
  async acceptRide(
    @CurrentUser() user: { userId: string },
    @Param('id') id: string,
  ): Promise<RideResponseDto> {
    return this.rideService.acceptRide(id, user.userId);
  }

  @Post(':id/arrive')
  @ApiOperation({ summary: 'Driver arrives at pickup' })
  @ApiResponse({ status: 200, description: 'Arrived at pickup', type: RideResponseDto })
  async arriveAtPickup(
    @CurrentUser() user: { userId: string },
    @Param('id') id: string,
  ): Promise<RideResponseDto> {
    return this.rideService.arriveAtPickup(id, user.userId);
  }

  @Post(':id/start')
  @ApiOperation({ summary: 'Start trip' })
  @ApiResponse({ status: 200, description: 'Trip started', type: RideResponseDto })
  async startTrip(
    @CurrentUser() user: { userId: string },
    @Param('id') id: string,
  ): Promise<RideResponseDto> {
    return this.rideService.startTrip(id, user.userId);
  }

  @Post(':id/complete')
  @ApiOperation({ summary: 'Complete trip' })
  @ApiResponse({ status: 200, description: 'Trip completed', type: RideResponseDto })
  async completeTrip(
    @CurrentUser() user: { userId: string },
    @Param('id') id: string,
  ): Promise<RideResponseDto> {
    return this.rideService.completeTrip(id, user.userId);
  }

  @Post(':id/cancel')
  @ApiOperation({ summary: 'Cancel ride' })
  @ApiResponse({ status: 200, description: 'Ride cancelled', type: RideResponseDto })
  async cancelRide(
    @CurrentUser() user: { userId: string },
    @Param('id') id: string,
    @Body('reason') reason?: string,
  ): Promise<RideResponseDto> {
    return this.rideService.cancelRide(id, user.userId, reason);
  }
}
