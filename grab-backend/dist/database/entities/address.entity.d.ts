import { User } from './user.entity';
export declare class Address {
    id: string;
    userId: string;
    user: User;
    label: string;
    address: string;
    location: string;
    isDefault: boolean;
}
