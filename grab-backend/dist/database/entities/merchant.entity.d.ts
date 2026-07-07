import { User } from './user.entity';
export declare enum MerchantType {
    RESTAURANT = "restaurant",
    STORE = "store",
    HOTEL = "hotel"
}
export declare class Merchant {
    id: string;
    userId: string;
    user: User;
    merchantType: MerchantType;
    name: string;
    description: string;
    address: string;
    location: string;
    phone: string;
    email: string;
    logoUrl: string;
    coverUrl: string;
    rating: number;
    totalOrders: number;
    isVerified: boolean;
    isActive: boolean;
    operatingHours: Record<string, unknown>;
    bankDetails: Record<string, unknown>;
    createdAt: Date;
    updatedAt: Date;
}
