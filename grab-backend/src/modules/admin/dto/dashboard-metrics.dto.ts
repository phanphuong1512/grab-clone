import { ApiProperty } from '@nestjs/swagger';

export class ServiceBreakdownDto {
  @ApiProperty({ description: 'Total ride orders today' })
  ride: number;

  @ApiProperty({ description: 'Total food orders today' })
  food: number;

  @ApiProperty({ description: 'Total express orders today' })
  express: number;

  @ApiProperty({ description: 'Total mart orders today' })
  mart: number;

  @ApiProperty({ description: 'Total hotel bookings today' })
  hotel: number;
}

export class DashboardMetricsDto {
  @ApiProperty({ description: 'Total number of active users' })
  activeUsers: number;

  @ApiProperty({ description: 'Number of drivers currently online' })
  onlineDrivers: number;

  @ApiProperty({ description: 'Number of currently active orders' })
  activeOrders: number;

  @ApiProperty({ description: 'Total revenue for today' })
  todayRevenue: number;

  @ApiProperty({ description: 'Breakdown of orders by service type', type: ServiceBreakdownDto })
  serviceBreakdown: ServiceBreakdownDto;
}
