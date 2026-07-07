import { Driver } from './driver.entity';
export declare enum VehicleType {
    CAR = "car",
    MOTORCYCLE = "motorcycle",
    BICYCLE = "bicycle",
    VAN = "van"
}
export declare class Vehicle {
    id: string;
    driverId: string;
    driver: Driver;
    type: VehicleType;
    make: string;
    model: string;
    year: number;
    color: string;
    plateNumber: string;
    isDefault: boolean;
}
