import { Repository } from 'typeorm';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { User } from '../../database/entities/user.entity';
import { RefreshToken } from '../../database/entities/refresh-token.entity';
import { RedisService } from '../../redis/redis.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { OtpSendDto } from './dto/otp-send.dto';
import { OtpVerifyDto } from './dto/otp-verify.dto';
import { TokenResponseDto } from './dto/token-response.dto';
export declare class AuthService {
    private readonly userRepository;
    private readonly refreshTokenRepository;
    private readonly jwtService;
    private readonly configService;
    private readonly redisService;
    constructor(userRepository: Repository<User>, refreshTokenRepository: Repository<RefreshToken>, jwtService: JwtService, configService: ConfigService, redisService: RedisService);
    register(registerDto: RegisterDto): Promise<TokenResponseDto>;
    loginByEmail(loginDto: LoginDto): Promise<TokenResponseDto>;
    loginByOTP(otpVerifyDto: OtpVerifyDto): Promise<TokenResponseDto>;
    sendOTP(otpSendDto: OtpSendDto): Promise<{
        message: string;
    }>;
    verifyOTP(otpVerifyDto: OtpVerifyDto): Promise<{
        message: string;
    }>;
    refreshToken(refreshToken: string): Promise<TokenResponseDto>;
    logout(userId: string): Promise<{
        message: string;
    }>;
    hashPassword(password: string): Promise<string>;
    verifyPassword(password: string, hash: string): Promise<boolean>;
    generateTokens(user: User): Promise<TokenResponseDto>;
}
