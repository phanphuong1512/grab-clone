import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { OtpSendDto } from './dto/otp-send.dto';
import { OtpVerifyDto } from './dto/otp-verify.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { TokenResponseDto } from './dto/token-response.dto';
export declare class AuthController {
    private readonly authService;
    constructor(authService: AuthService);
    register(registerDto: RegisterDto): Promise<TokenResponseDto>;
    login(loginDto: LoginDto): Promise<TokenResponseDto>;
    loginByOTP(otpVerifyDto: OtpVerifyDto): Promise<TokenResponseDto>;
    sendOTP(otpSendDto: OtpSendDto): Promise<{
        message: string;
    }>;
    verifyOTP(otpVerifyDto: OtpVerifyDto): Promise<{
        message: string;
    }>;
    refreshToken(refreshTokenDto: RefreshTokenDto): Promise<TokenResponseDto>;
    logout(user: {
        userId: string;
    }): Promise<{
        message: string;
    }>;
}
