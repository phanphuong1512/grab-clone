import { Driver } from './driver.entity';
export declare enum DocumentStatus {
    PENDING = "pending",
    APPROVED = "approved",
    REJECTED = "rejected"
}
export declare class DriverDocument {
    id: string;
    driverId: string;
    driver: Driver;
    docType: string;
    fileUrl: string;
    status: DocumentStatus;
    expiryDate: Date;
    reviewedBy: string;
    reviewedAt: Date;
}
