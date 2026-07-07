import {
  Controller,
  Get,
  Put,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
  Req,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
} from '@nestjs/swagger';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { UserRole } from '../../database/entities/user.entity';
import { AdminService } from './admin.service';
import { DashboardService } from './dashboard.service';
import { ReportsService } from './reports.service';
import { ListUsersDto } from './dto/list-users.dto';
import { ManageUserDto } from './dto/manage-user.dto';
import { VerifyMerchantDto } from './dto/verify-merchant.dto';
import { VerifyDriverDto } from './dto/verify-driver.dto';
import { ReportQueryDto, ReportType, ReportGroupBy } from './dto/report-query.dto';
import { DashboardMetricsDto } from './dto/dashboard-metrics.dto';

@ApiTags('Admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN)
@Controller('admin')
export class AdminController {
  constructor(
    private readonly adminService: AdminService,
    private readonly dashboardService: DashboardService,
    private readonly reportsService: ReportsService,
  ) {}

  @Get('dashboard')
  @ApiOperation({ summary: 'Get platform dashboard metrics' })
  @ApiResponse({ status: 200, description: 'Dashboard metrics', type: DashboardMetricsDto })
  async getDashboard(): Promise<DashboardMetricsDto> {
    return this.dashboardService.getDashboard();
  }

  @Get('users')
  @ApiOperation({ summary: 'List all users with filters' })
  @ApiResponse({ status: 200, description: 'Paginated list of users' })
  async listUsers(@Query() query: ListUsersDto) {
    return this.adminService.listUsers(query);
  }

  @Put('users/:id')
  @ApiOperation({ summary: 'Edit user details' })
  @ApiResponse({ status: 200, description: 'Updated user' })
  @ApiResponse({ status: 404, description: 'User not found' })
  async editUser(
    @Param('id') id: string,
    @Body() dto: ManageUserDto,
    @Req() req: { user: { userId: string } },
  ) {
    const user = await this.adminService.editUser(id, dto);
    await this.adminService.createAuditLog(
      req.user.userId,
      'edit_user',
      'user',
      id,
      dto as unknown as Record<string, unknown>,
    );
    return user;
  }

  @Post('users/:id/suspend')
  @ApiOperation({ summary: 'Suspend a user' })
  @ApiResponse({ status: 200, description: 'User suspended' })
  @ApiResponse({ status: 400, description: 'User already suspended' })
  @ApiResponse({ status: 404, description: 'User not found' })
  async suspendUser(
    @Param('id') id: string,
    @Req() req: { user: { userId: string } },
  ) {
    const user = await this.adminService.suspendUser(id);
    await this.adminService.createAuditLog(
      req.user.userId,
      'suspend_user',
      'user',
      id,
    );
    return user;
  }

  @Get('merchants')
  @ApiOperation({ summary: 'List all merchants with filters' })
  @ApiResponse({ status: 200, description: 'Paginated list of merchants' })
  async listMerchants(@Query() query: ListUsersDto) {
    return this.adminService.listMerchants(query);
  }

  @Post('merchants/:id/verify')
  @ApiOperation({ summary: 'Approve or reject a merchant' })
  @ApiResponse({ status: 200, description: 'Merchant verification updated' })
  @ApiResponse({ status: 404, description: 'Merchant not found' })
  async verifyMerchant(
    @Param('id') id: string,
    @Body() dto: VerifyMerchantDto,
    @Req() req: { user: { userId: string } },
  ) {
    const merchant = await this.adminService.verifyMerchant(id, dto);
    await this.adminService.createAuditLog(
      req.user.userId,
      dto.approved ? 'approve_merchant' : 'reject_merchant',
      'merchant',
      id,
      dto as unknown as Record<string, unknown>,
    );
    return merchant;
  }

  @Get('drivers')
  @ApiOperation({ summary: 'List all drivers with filters' })
  @ApiResponse({ status: 200, description: 'Paginated list of drivers' })
  async listDrivers(@Query() query: ListUsersDto) {
    return this.adminService.listDrivers(query);
  }

  @Post('drivers/:id/verify')
  @ApiOperation({ summary: 'Approve or reject a driver' })
  @ApiResponse({ status: 200, description: 'Driver verification updated' })
  @ApiResponse({ status: 404, description: 'Driver not found' })
  async verifyDriver(
    @Param('id') id: string,
    @Body() dto: VerifyDriverDto,
    @Req() req: { user: { userId: string } },
  ) {
    const driver = await this.adminService.verifyDriver(id, dto);
    await this.adminService.createAuditLog(
      req.user.userId,
      dto.approved ? 'approve_driver' : 'reject_driver',
      'driver',
      id,
      dto as unknown as Record<string, unknown>,
    );
    return driver;
  }

  @Get('orders')
  @ApiOperation({ summary: 'List all orders across services' })
  @ApiResponse({ status: 200, description: 'All orders' })
  async listOrders(@Query() query: ListUsersDto) {
    return this.adminService.listOrders(query);
  }

  @Get('reports/:type')
  @ApiOperation({ summary: 'Generate reports (revenue, users, orders, top_performers)' })
  @ApiResponse({ status: 200, description: 'Report data' })
  async getReport(
    @Param('type') type: ReportType,
    @Query() query: ReportQueryDto,
  ) {
    const groupBy = query.groupBy ?? ReportGroupBy.DAY;

    switch (type) {
      case ReportType.REVENUE:
        return this.reportsService.getRevenueReport(
          groupBy,
          query.startDate,
          query.endDate,
        );
      case ReportType.USERS:
        return this.reportsService.getUserGrowthReport(
          groupBy,
          query.startDate,
          query.endDate,
        );
      case ReportType.ORDERS:
        return this.reportsService.getOrderVolumeReport(
          groupBy,
          query.startDate,
          query.endDate,
        );
      case ReportType.TOP_PERFORMERS:
        return this.reportsService.getTopPerformers(
          'customers',
          query.limit,
        );
      default:
        return { data: [] };
    }
  }

  @Get('support-tickets')
  @ApiOperation({ summary: 'List all support tickets' })
  @ApiResponse({ status: 200, description: 'Paginated list of support tickets' })
  async listSupportTickets(@Query() query: ListUsersDto) {
    return this.adminService.listSupportTickets(query);
  }

  @Put('support-tickets/:id')
  @ApiOperation({ summary: 'Update a support ticket' })
  @ApiResponse({ status: 200, description: 'Updated ticket' })
  @ApiResponse({ status: 404, description: 'Ticket not found' })
  async updateSupportTicket(
    @Param('id') id: string,
    @Body() updates: Record<string, unknown>,
    @Req() req: { user: { userId: string } },
  ) {
    const ticket = await this.adminService.updateSupportTicket(id, updates);
    await this.adminService.createAuditLog(
      req.user.userId,
      'update_ticket',
      'support_ticket',
      id,
      updates,
    );
    return ticket;
  }

  @Get('audit-logs')
  @ApiOperation({ summary: 'View admin audit trail' })
  @ApiResponse({ status: 200, description: 'Paginated audit logs' })
  async listAuditLogs(@Query() query: ListUsersDto) {
    return this.adminService.listAuditLogs(query);
  }
}
