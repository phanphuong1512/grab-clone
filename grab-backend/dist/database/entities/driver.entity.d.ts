import { User } from './user.entity';
export declare enum DriverType {
    RIDE = "ride",
    DELIVERY = "delivery",
    BOTH = "both"
}
export declare enum DriverStatus {
    OFFLINE = "offline",
    ONLINE = "online",
    BUSY = "busy",
    SUSPENDED = "suspended"
}
export declare class Driver {
    id: string;
    userId: string;
    user: User;
    driverType: DriverType;
    status: DriverStatus;
    currentLocation: string;
    rating: number;
    totalTrips: number;
    totalEarnings: number;
    isVerified: boolean;
    createdAt: Date;
    updatedAt: Date;
}
