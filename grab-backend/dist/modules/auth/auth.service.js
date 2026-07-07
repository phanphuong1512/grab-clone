"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __param = (this && this.__param) || function (paramIndex, decorator) {
    return function (target, key) { decorator(target, key, paramIndex); }
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.AuthService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const jwt_1 = require("@nestjs/jwt");
const config_1 = require("@nestjs/config");
const bcrypt = __importStar(require("bcrypt"));
const user_entity_1 = require("../../database/entities/user.entity");
const refresh_token_entity_1 = require("../../database/entities/refresh-token.entity");
const redis_service_1 = require("../../redis/redis.service");
let AuthService = class AuthService {
    userRepository;
    refreshTokenRepository;
    jwtService;
    configService;
    redisService;
    constructor(userRepository, refreshTokenRepository, jwtService, configService, redisService) {
        this.userRepository = userRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.jwtService = jwtService;
        this.configService = configService;
        this.redisService = redisService;
    }
    async register(registerDto) {
        const { email, phone, password, fullName } = registerDto;
        if (email) {
            const existingUser = await this.userRepository.findOne({ where: { email } });
            if (existingUser) {
                throw new common_1.ConflictException('Email already registered');
            }
        }
        if (phone) {
            const existingUser = await this.userRepository.findOne({ where: { phone } });
            if (existingUser) {
                throw new common_1.ConflictException('Phone already registered');
            }
        }
        const passwordHash = await this.hashPassword(password);
        const user = this.userRepository.create({
            email,
            phone,
            passwordHash,
            fullName,
            role: user_entity_1.UserRole.CUSTOMER,
        });
        const savedUser = await this.userRepository.save(user);
        return this.generateTokens(savedUser);
    }
    async loginByEmail(loginDto) {
        const { email, password } = loginDto;
        const user = await this.userRepository.findOne({ where: { email } });
        if (!user) {
            throw new common_1.UnauthorizedException('Invalid credentials');
        }
        const isPasswordValid = await this.verifyPassword(password, user.passwordHash);
        if (!isPasswordValid) {
            throw new common_1.UnauthorizedException('Invalid credentials');
        }
        return this.generateTokens(user);
    }
    async loginByOTP(otpVerifyDto) {
        const { phone, code } = otpVerifyDto;
        const user = await this.userRepository.findOne({ where: { phone } });
        if (!user) {
            throw new common_1.UnauthorizedException('User not found');
        }
        const storedCode = await this.redisService.get(`otp:${phone}`);
        if (!storedCode || storedCode !== code) {
            throw new common_1.UnauthorizedException('Invalid or expired OTP');
        }
        await this.redisService.del(`otp:${phone}`);
        return this.generateTokens(user);
    }
    async sendOTP(otpSendDto) {
        const { phone } = otpSendDto;
        const user = await this.userRepository.findOne({ where: { phone } });
        if (!user) {
            throw new common_1.BadRequestException('Phone number not registered');
        }
        const code = Math.floor(100000 + Math.random() * 900000).toString();
        const expiryMinutes = this.configService.get('OTP_EXPIRY_MINUTES') ?? 5;
        await this.redisService.set(`otp:${phone}`, code, expiryMinutes * 60);
        return { message: 'OTP sent successfully' };
    }
    async verifyOTP(otpVerifyDto) {
        const { phone, code } = otpVerifyDto;
        const storedCode = await this.redisService.get(`otp:${phone}`);
        if (!storedCode || storedCode !== code) {
            throw new common_1.UnauthorizedException('Invalid or expired OTP');
        }
        await this.redisService.del(`otp:${phone}`);
        const user = await this.userRepository.findOne({ where: { phone } });
        if (user) {
            user.isVerified = true;
            await this.userRepository.save(user);
        }
        return { message: 'OTP verified successfully' };
    }
    async refreshToken(refreshToken) {
        try {
            const payload = this.jwtService.verify(refreshToken, {
                secret: this.configService.get('JWT_REFRESH_SECRET'),
            });
            const storedToken = await this.refreshTokenRepository.findOne({
                where: { token: refreshToken },
            });
            if (!storedToken) {
                throw new common_1.UnauthorizedException('Invalid refresh token');
            }
            await this.refreshTokenRepository.remove(storedToken);
            const user = await this.userRepository.findOne({ where: { id: payload.sub } });
            if (!user) {
                throw new common_1.UnauthorizedException('User not found');
            }
            return this.generateTokens(user);
        }
        catch {
            throw new common_1.UnauthorizedException('Invalid refresh token');
        }
    }
    async logout(userId) {
        await this.refreshTokenRepository.delete({ userId });
        return { message: 'Logged out successfully' };
    }
    async hashPassword(password) {
        return bcrypt.hash(password, 10);
    }
    async verifyPassword(password, hash) {
        return bcrypt.compare(password, hash);
    }
    async generateTokens(user) {
        const payload = { sub: user.id, role: user.role };
        const jwtSecret = this.configService.get('JWT_SECRET') ?? 'default-secret';
        const jwtExpiry = this.configService.get('JWT_EXPIRY') ?? '15m';
        const refreshSecret = this.configService.get('JWT_REFRESH_SECRET') ?? 'default-refresh-secret';
        const refreshExpiry = this.configService.get('JWT_REFRESH_EXPIRY') ?? '7d';
        const [accessToken, refreshToken] = await Promise.all([
            this.jwtService.signAsync(payload, {
                secret: jwtSecret,
                expiresIn: jwtExpiry,
            }),
            this.jwtService.signAsync(payload, {
                secret: refreshSecret,
                expiresIn: refreshExpiry,
            }),
        ]);
        const refreshTokenEntity = this.refreshTokenRepository.create({
            userId: user.id,
            token: refreshToken,
            expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
        });
        await this.refreshTokenRepository.save(refreshTokenEntity);
        return { accessToken, refreshToken };
    }
};
exports.AuthService = AuthService;
exports.AuthService = AuthService = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(user_entity_1.User)),
    __param(1, (0, typeorm_1.InjectRepository)(refresh_token_entity_1.RefreshToken)),
    __metadata("design:paramtypes", [typeorm_2.Repository,
        typeorm_2.Repository,
        jwt_1.JwtService,
        config_1.ConfigService,
        redis_service_1.RedisService])
], AuthService);
//# sourceMappingURL=auth.service.js.map