import { Injectable } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';
import { Request } from 'express';

@Injectable()
export class JwtRefreshStrategy extends PassportStrategy(Strategy, 'jwt-refresh') {
  constructor(private readonly configService: ConfigService) {
    super({
      jwtFromRequest: ExtractJwt.fromBodyField('refreshToken'),
      ignoreExpiration: false,
      secretOrKey: configService.get<string>('JWT_REFRESH_SECRET') ?? 'default-refresh-secret',
      passReqToCallback: true as const,
    });
  }

  validate(req: Request, payload: { sub: string; role: string }): { userId: string; role: string; refreshToken: string } {
    const refreshToken = req.body.refreshToken;
    return { userId: payload.sub, role: payload.role, refreshToken };
  }
}
