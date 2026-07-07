import {
  Controller,
  Get,
  Put,
  Post,
  Delete,
  Body,
  Param,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { UserService } from './user.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { CreateAddressDto } from './dto/create-address.dto';
import { UpdateAddressDto } from './dto/update-address.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User } from '../../database/entities/user.entity';
import { Address } from '../../database/entities/address.entity';

@ApiTags('users')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('users')
export class UserController {
  constructor(private readonly userService: UserService) {}

  @Get('me')
  @ApiOperation({ summary: 'Get current user profile' })
  @ApiResponse({ status: 200, description: 'User profile', type: User })
  async getProfile(@CurrentUser() user: { userId: string }): Promise<User> {
    return this.userService.getProfile(user.userId);
  }

  @Put('me')
  @ApiOperation({ summary: 'Update current user profile' })
  @ApiResponse({ status: 200, description: 'Updated user profile', type: User })
  async updateProfile(
    @CurrentUser() user: { userId: string },
    @Body() updateProfileDto: UpdateProfileDto,
  ): Promise<User> {
    return this.userService.updateProfile(user.userId, updateProfileDto);
  }

  @Get('me/addresses')
  @ApiOperation({ summary: 'List user addresses' })
  @ApiResponse({ status: 200, description: 'List of addresses', type: [Address] })
  async listAddresses(@CurrentUser() user: { userId: string }): Promise<Address[]> {
    return this.userService.listAddresses(user.userId);
  }

  @Post('me/addresses')
  @ApiOperation({ summary: 'Create a new address' })
  @ApiResponse({ status: 201, description: 'Address created', type: Address })
  async createAddress(
    @CurrentUser() user: { userId: string },
    @Body() createAddressDto: CreateAddressDto,
  ): Promise<Address> {
    return this.userService.createAddress(user.userId, createAddressDto);
  }

  @Put('me/addresses/:id')
  @ApiOperation({ summary: 'Update an address' })
  @ApiResponse({ status: 200, description: 'Address updated', type: Address })
  async updateAddress(
    @CurrentUser() user: { userId: string },
    @Param('id') addressId: string,
    @Body() updateAddressDto: UpdateAddressDto,
  ): Promise<Address> {
    return this.userService.updateAddress(user.userId, addressId, updateAddressDto);
  }

  @Delete('me/addresses/:id')
  @ApiOperation({ summary: 'Delete an address' })
  @ApiResponse({ status: 200, description: 'Address deleted' })
  async deleteAddress(
    @CurrentUser() user: { userId: string },
    @Param('id') addressId: string,
  ): Promise<void> {
    return this.userService.deleteAddress(user.userId, addressId);
  }
}
