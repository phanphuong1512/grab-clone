import { Repository } from 'typeorm';
import { User } from '../../database/entities/user.entity';
import { Address } from '../../database/entities/address.entity';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { CreateAddressDto } from './dto/create-address.dto';
import { UpdateAddressDto } from './dto/update-address.dto';
export declare class UserService {
    private readonly userRepository;
    private readonly addressRepository;
    constructor(userRepository: Repository<User>, addressRepository: Repository<Address>);
    getProfile(userId: string): Promise<User>;
    updateProfile(userId: string, updateProfileDto: UpdateProfileDto): Promise<User>;
    createAddress(userId: string, createAddressDto: CreateAddressDto): Promise<Address>;
    listAddresses(userId: string): Promise<Address[]>;
    updateAddress(userId: string, addressId: string, updateAddressDto: UpdateAddressDto): Promise<Address>;
    deleteAddress(userId: string, addressId: string): Promise<void>;
}
