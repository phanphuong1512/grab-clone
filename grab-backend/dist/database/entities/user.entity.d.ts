export declare enum UserRole {
    CUSTOMER = "customer",
    DRIVER = "driver",
    DELIVERY_PARTNER = "delivery_partner",
    MERCHANT = "merchant",
    ADMIN = "admin"
}
export declare class User {
    id: string;
    phone: string;
    email: string;
    passwordHash: string;
    fullName: string;
    avatarUrl: string;
    role: UserRole;
    isVerified: boolean;
    isActive: boolean;
    fcmToken: string;
    createdAt: Date;
    updatedAt: Date;
}
