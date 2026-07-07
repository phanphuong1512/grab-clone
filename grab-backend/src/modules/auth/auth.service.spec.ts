import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { UnauthorizedException, ConflictException } from '@nestjs/common';
import { AuthService } from './auth.service';
import { User, UserRole } from '../../database/entities/user.entity';
import { RefreshToken } from '../../database/entities/refresh-token.entity';
import { RedisService } from '../../redis/redis.service';

describe('AuthService', () => {
  let service: AuthService;
  let userRepository: { findOne: jest.Mock; create: jest.Mock; save: jest.Mock };
  let refreshTokenRepository: { findOne: jest.Mock; create: jest.Mock; save: jest.Mock; remove: jest.Mock; delete: jest.Mock };
  let redisService: { get: jest.Mock; set: jest.Mock; del: jest.Mock };

  beforeEach(async () => {
    userRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };

    refreshTokenRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      remove: jest.fn(),
      delete: jest.fn(),
    };

    redisService = {
      get: jest.fn(),
      set: jest.fn(),
      del: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: getRepositoryToken(User),
          useValue: userRepository,
        },
        {
          provide: getRepositoryToken(RefreshToken),
          useValue: refreshTokenRepository,
        },
        {
          provide: JwtService,
          useValue: {
            signAsync: jest.fn().mockResolvedValue('token'),
            verify: jest.fn(),
          },
        },
        {
          provide: ConfigService,
          useValue: {
            get: jest.fn().mockImplementation((key: string) => {
              const config: Record<string, string | number> = {
                JWT_SECRET: 'test-secret',
                JWT_REFRESH_SECRET: 'test-refresh-secret',
                JWT_EXPIRY: '15m',
                JWT_REFRESH_EXPIRY: '7d',
                OTP_EXPIRY_MINUTES: 5,
              };
              return config[key];
            }),
          },
        },
        {
          provide: RedisService,
          useValue: redisService,
        },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
  });

  describe('register', () => {
    it('should register a new user successfully', async () => {
      const registerDto = {
        fullName: 'Test User',
        email: 'test@example.com',
        password: 'password123',
      };

      userRepository.findOne.mockResolvedValue(null);
      userRepository.create.mockReturnValue({ id: '1', ...registerDto });
      userRepository.save.mockResolvedValue({ id: '1', ...registerDto });

      const result = await service.register(registerDto);

      expect(result).toHaveProperty('accessToken');
      expect(result).toHaveProperty('refreshToken');
    });

    it('should throw ConflictException if email already exists', async () => {
      const registerDto = {
        fullName: 'Test User',
        email: 'test@example.com',
        password: 'password123',
      };

      userRepository.findOne.mockResolvedValue({ id: '1' });

      await expect(service.register(registerDto)).rejects.toThrow(ConflictException);
    });
  });

  describe('loginByEmail', () => {
    it('should login successfully with valid credentials', async () => {
      const loginDto = {
        email: 'test@example.com',
        password: 'password123',
      };

      userRepository.findOne.mockResolvedValue({
        id: '1',
        email: 'test@example.com',
        passwordHash: 'hashedPassword',
        role: UserRole.CUSTOMER,
      });

      jest.spyOn(service, 'verifyPassword').mockResolvedValue(true);

      const result = await service.loginByEmail(loginDto);

      expect(result).toHaveProperty('accessToken');
      expect(result).toHaveProperty('refreshToken');
    });

    it('should throw UnauthorizedException with invalid credentials', async () => {
      const loginDto = {
        email: 'test@example.com',
        password: 'wrongpassword',
      };

      userRepository.findOne.mockResolvedValue(null);

      await expect(service.loginByEmail(loginDto)).rejects.toThrow(UnauthorizedException);
    });
  });

  describe('sendOTP', () => {
    it('should send OTP successfully', async () => {
      const otpSendDto = { phone: '+1234567890' };

      userRepository.findOne.mockResolvedValue({ id: '1' });
      redisService.set.mockResolvedValue(undefined);

      const result = await service.sendOTP(otpSendDto);

      expect(result).toEqual({ message: 'OTP sent successfully' });
      expect(redisService.set).toHaveBeenCalled();
    });
  });

  describe('verifyOTP', () => {
    it('should verify OTP successfully', async () => {
      const otpVerifyDto = { phone: '+1234567890', code: '123456' };

      redisService.get.mockResolvedValue('123456');
      redisService.del.mockResolvedValue(undefined);
      userRepository.findOne.mockResolvedValue({ id: '1', isVerified: false });
      userRepository.save.mockResolvedValue({ id: '1', isVerified: true });

      const result = await service.verifyOTP(otpVerifyDto);

      expect(result).toEqual({ message: 'OTP verified successfully' });
    });

    it('should throw UnauthorizedException with invalid OTP', async () => {
      const otpVerifyDto = { phone: '+1234567890', code: '123456' };

      redisService.get.mockResolvedValue(null);

      await expect(service.verifyOTP(otpVerifyDto)).rejects.toThrow(UnauthorizedException);
    });
  });

  describe('refreshToken', () => {
    it('should refresh token successfully', async () => {
      const refreshToken = 'valid-refresh-token';

      jest.spyOn(service['jwtService'], 'verify').mockReturnValue({ sub: '1', role: UserRole.CUSTOMER });
      refreshTokenRepository.findOne.mockResolvedValue({ id: '1', token: refreshToken });
      userRepository.findOne.mockResolvedValue({ id: '1', role: UserRole.CUSTOMER });

      const result = await service.refreshToken(refreshToken);

      expect(result).toHaveProperty('accessToken');
      expect(result).toHaveProperty('refreshToken');
    });
  });
});
