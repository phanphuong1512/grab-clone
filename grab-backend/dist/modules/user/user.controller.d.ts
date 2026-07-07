import { UserService } from './user.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { CreateAddressDto } from './dto/create-address.dto';
import { UpdateAddressDto } from './dto/update-address.dto';
import { User } from '../../database/entities/user.entity';
import { Address } from '../../database/entities/address.entity';
export declare class UserController {
    private readonly userService;
    constructor(userService: UserService);
    getProfile(user: {
        userId: string;
    }): Promise<User>;
    updateProfile(user: {
        userId: string;
    }, updateProfileDto: UpdateProfileDto): Promise<User>;
    listAddresses(user: {
        userId: string;
    }): Promise<Address[]>;
    createAddress(user: {
        userId: string;
    }, createAddressDto: CreateAddressDto): Promise<Address>;
    updateAddress(user: {
        userId: string;
    }, addressId: string, updateAddressDto: UpdateAddressDto): Promise<Address>;
    deleteAddress(user: {
        userId: string;
    }, addressId: string): Promise<void>;
}
