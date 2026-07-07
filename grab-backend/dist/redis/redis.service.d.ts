import { OnModuleDestroy } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
export declare class RedisService implements OnModuleDestroy {
    private readonly configService;
    private readonly client;
    constructor(configService: ConfigService);
    get(key: string): Promise<string | null>;
    set(key: string, value: string, expiryInSeconds?: number): Promise<void>;
    del(key: string): Promise<void>;
    expire(key: string, seconds: number): Promise<void>;
    onModuleDestroy(): void;
}
