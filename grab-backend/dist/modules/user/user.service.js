"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __param = (this && this.__param) || function (paramIndex, decorator) {
    return function (target, key) { decorator(target, key, paramIndex); }
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.UserService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const user_entity_1 = require("../../database/entities/user.entity");
const address_entity_1 = require("../../database/entities/address.entity");
let UserService = class UserService {
    userRepository;
    addressRepository;
    constructor(userRepository, addressRepository) {
        this.userRepository = userRepository;
        this.addressRepository = addressRepository;
    }
    async getProfile(userId) {
        const user = await this.userRepository.findOne({ where: { id: userId } });
        if (!user) {
            throw new common_1.NotFoundException('User not found');
        }
        return user;
    }
    async updateProfile(userId, updateProfileDto) {
        const user = await this.getProfile(userId);
        const updatedUser = {
            ...user,
            ...updateProfileDto,
        };
        return this.userRepository.save(updatedUser);
    }
    async createAddress(userId, createAddressDto) {
        const address = this.addressRepository.create({
            userId,
            ...createAddressDto,
        });
        return this.addressRepository.save(address);
    }
    async listAddresses(userId) {
        return this.addressRepository.find({ where: { userId } });
    }
    async updateAddress(userId, addressId, updateAddressDto) {
        const address = await this.addressRepository.findOne({
            where: { id: addressId, userId },
        });
        if (!address) {
            throw new common_1.NotFoundException('Address not found');
        }
        const updatedAddress = {
            ...address,
            ...updateAddressDto,
        };
        return this.addressRepository.save(updatedAddress);
    }
    async deleteAddress(userId, addressId) {
        const address = await this.addressRepository.findOne({
            where: { id: addressId, userId },
        });
        if (!address) {
            throw new common_1.NotFoundException('Address not found');
        }
        await this.addressRepository.remove(address);
    }
};
exports.UserService = UserService;
exports.UserService = UserService = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(user_entity_1.User)),
    __param(1, (0, typeorm_1.InjectRepository)(address_entity_1.Address)),
    __metadata("design:paramtypes", [typeorm_2.Repository,
        typeorm_2.Repository])
], UserService);
//# sourceMappingURL=user.service.js.map