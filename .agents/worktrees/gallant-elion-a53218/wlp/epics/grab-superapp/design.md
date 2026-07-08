# Technical Design: Grab Super-App

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    Flutter Mobile Apps                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ Customer │  │  Driver  │  │ Merchant │  │  Admin   │       │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘       │
│       │              │              │              │             │
│       └──────────────┴──────────────┴──────────────┘             │
│                           │ REST / WebSocket                    │
└───────────────────────────┼─────────────────────────────────────┘
                            │
┌───────────────────────────┼─────────────────────────────────────┐
│                NestJS Backend (TypeScript)                      │
│                    ┌──────┴──────┐                              │
│                    │   NestJS    │  ┌─────────────────┐         │
│                    │   Gateway   │  │   Guards &      │         │
│                    │  + WebSocket│  │   Middleware     │         │
│                    └──────┬──────┘  │ - Auth (JWT)    │         │
│                           │         │ - Rate Limit    │         │
│       ┌───────────────────┼─────────│ - Logging       │         │
│       │                   │         │ - Validation    │         │
│  ┌────┴────┐  ┌───────────┴──────┐  └─────────────────┘         │
│  │  Auth   │  │   NestJS Modules │                              │
│  │ Module  │  │  (Ride/Food/     │                              │
│  └─────────┘  │   Express/Mart/  │                              │
│               │   Hotel/Payment/ │                              │
│               │   Rating/Chat/   │                              │
│               │   Notification/  │                              │
│               │   Promotion/     │                              │
│               │   Search/Admin)  │                              │
│               └───────┬──────────┘                              │
│                       │                                         │
│          ┌────────────┼────────────┐                            │
│          │            │            │                            │
│    ┌─────┴─────┐ ┌────┴────┐ ┌────┴──────┐                     │
│    │PostgreSQL │ │  Redis  │ │ BullMQ    │                     │
│    │ + PostGIS │ │  Cache  │ │ (Queue)   │                     │
│    │ (TypeORM) │ │         │ │           │                     │
│    └───────────┘ └─────────┘ └───────────┘                     │
└─────────────────────────────────────────────────────────────────┘
```

## Technology Choices

| Component | Technology | Rationale |
|-----------|-----------|-----------|
| Mobile Apps | Flutter 3.x + Dart | Single codebase for iOS/Android, rich widget library |
| Backend | NestJS 10+ (TypeScript) | Modular architecture, DI, excellent TypeScript support, mature ecosystem |
| ORM | TypeORM | Decorator-based entities, migration support, PostGIS support |
| Database | PostgreSQL 16 + PostGIS 3.4 | ACID compliance, geospatial queries, JSON support |
| Cache | Redis 7 (ioredis) | Caching, pub/sub, rate limiting, session store |
| Queue | BullMQ (Redis-backed) | Job queues for async tasks (notifications, payouts) |
| Real-time | @nestjs/websockets + socket.io | Bidirectional for location tracking, order status, chat |
| Auth | @nestjs/jwt + @nestjs/passport | JWT + OTP with passport strategies |
| Validation | class-validator + class-transformer | Decorator-based DTO validation |
| API Docs | @nestjs/swagger | Auto-generated Swagger/OpenAPI docs |
| Logging | nestjs-pino (pino) | High performance structured logging |
| Config | @nestjs/config | Environment-based configuration with validation |
| Testing | Jest + supertest | Unit and e2e testing |

## Project Structure

### NestJS Backend
```
grab-backend/
├── src/
│   ├── main.ts                          # Bootstrap NestJS app
│   ├── app.module.ts                    # Root module
│   ├── config/
│   │   ├── config.module.ts             # Config module with validation
│   │   └── config.schema.ts             # Joi/env validation schema
│   ├── common/
│   │   ├── guards/
│   │   │   ├── jwt-auth.guard.ts
│   │   │   ├── roles.guard.ts
│   │   │   └── throttle.guard.ts
│   │   ├── interceptors/
│   │   │   ├── logging.interceptor.ts
│   │   │   ├── transform.interceptor.ts
│   │   │   └── timeout.interceptor.ts
│   │   ├── filters/
│   │   │   └── http-exception.filter.ts
│   │   ├── decorators/
│   │   │   ├── current-user.decorator.ts
│   │   │   ├── roles.decorator.ts
│   │   │   └── api-paginated.decorator.ts
│   │   ├── dto/
│   │   │   └── pagination.dto.ts
│   │   └── interfaces/
│   │       └── paginated-result.interface.ts
│   ├── database/
│   │   ├── database.module.ts           # TypeORM config
│   │   ├── entities/                    # TypeORM entities
│   │   │   ├── user.entity.ts
│   │   │   ├── driver.entity.ts
│   │   │   ├── vehicle.entity.ts
│   │   │   ├── driver-document.entity.ts
│   │   │   ├── merchant.entity.ts
│   │   │   ├── address.entity.ts
│   │   │   ├── refresh-token.entity.ts
│   │   │   ├── ride-request.entity.ts
│   │   │   ├── ride-trip.entity.ts
│   │   │   ├── surge-zone.entity.ts
│   │   │   ├── menu.entity.ts
│   │   │   ├── menu-category.entity.ts
│   │   │   ├── menu-item.entity.ts
│   │   │   ├── menu-item-variant.entity.ts
│   │   │   ├── food-order.entity.ts
│   │   │   ├── food-order-item.entity.ts
│   │   │   ├── express-order.entity.ts
│   │   │   ├── store.entity.ts
│   │   │   ├── product.entity.ts
│   │   │   ├── product-category.entity.ts
│   │   │   ├── mart-order.entity.ts
│   │   │   ├── mart-order-item.entity.ts
│   │   │   ├── hotel-room.entity.ts
│   │   │   ├── hotel-booking.entity.ts
│   │   │   ├── wallet.entity.ts
│   │   │   ├── wallet-transaction.entity.ts
│   │   │   ├── payment.entity.ts
│   │   │   ├── payment-method.entity.ts
│   │   │   ├── payout.entity.ts
│   │   │   ├── rating.entity.ts
│   │   │   ├── notification.entity.ts
│   │   │   ├── conversation.entity.ts
│   │   │   ├── chat-message.entity.ts
│   │   │   ├── promotion.entity.ts
│   │   │   ├── promo-code.entity.ts
│   │   │   ├── referral.entity.ts
│   │   │   ├── rewards-point.entity.ts
│   │   │   ├── service-zone.entity.ts
│   │   │   ├── support-ticket.entity.ts
│   │   │   └── audit-log.entity.ts
│   │   ├── migrations/                  # TypeORM migrations
│   │   └── seeds/                       # Seed data
│   ├── redis/
│   │   ├── redis.module.ts              # Redis connection module
│   │   └── redis.service.ts             # Redis client wrapper
│   ├── websocket/
│   │   ├── websocket.module.ts
│   │   ├── websocket.gateway.ts         # Main WS gateway
│   │   └── websocket.adapter.ts         # Auth adapter for WS
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── auth.module.ts
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── strategies/
│   │   │   │   ├── jwt.strategy.ts
│   │   │   │   └── jwt-refresh.strategy.ts
│   │   │   └── dto/
│   │   │       ├── register.dto.ts
│   │   │       ├── login.dto.ts
│   │   │       ├── otp.dto.ts
│   │   │       └── token-response.dto.ts
│   │   ├── user/
│   │   │   ├── user.module.ts
│   │   │   ├── user.controller.ts
│   │   │   ├── user.service.ts
│   │   │   └── dto/
│   │   ├── driver/
│   │   │   ├── driver.module.ts
│   │   │   ├── driver.controller.ts
│   │   │   ├── driver.service.ts
│   │   │   └── dto/
│   │   ├── merchant/
│   │   │   ├── merchant.module.ts
│   │   │   ├── merchant.controller.ts
│   │   │   ├── merchant.service.ts
│   │   │   └── dto/
│   │   ├── ride/
│   │   │   ├── ride.module.ts
│   │   │   ├── ride.controller.ts
│   │   │   ├── ride.service.ts
│   │   │   ├── ride-matching.service.ts
│   │   │   ├── surge-pricing.service.ts
│   │   │   └── dto/
│   │   ├── food/
│   │   │   ├── food.module.ts
│   │   │   ├── food.controller.ts
│   │   │   ├── food.service.ts
│   │   │   ├── menu.service.ts
│   │   │   ├── food-order.service.ts
│   │   │   └── dto/
│   │   ├── express/
│   │   │   ├── express.module.ts
│   │   │   ├── express.controller.ts
│   │   │   ├── express.service.ts
│   │   │   └── dto/
│   │   ├── mart/
│   │   │   ├── mart.module.ts
│   │   │   ├── mart.controller.ts
│   │   │   ├── store.service.ts
│   │   │   ├── product.service.ts
│   │   │   ├── mart-order.service.ts
│   │   │   └── dto/
│   │   ├── hotel/
│   │   │   ├── hotel.module.ts
│   │   │   ├── hotel.controller.ts
│   │   │   ├── hotel.service.ts
│   │   │   ├── booking.service.ts
│   │   │   └── dto/
│   │   ├── payment/
│   │   │   ├── payment.module.ts
│   │   │   ├── payment.controller.ts
│   │   │   ├── wallet.service.ts
│   │   │   ├── payment.service.ts
│   │   │   ├── payout.service.ts
│   │   │   └── dto/
│   │   ├── rating/
│   │   │   ├── rating.module.ts
│   │   │   ├── rating.controller.ts
│   │   │   ├── rating.service.ts
│   │   │   └── dto/
│   │   ├── chat/
│   │   │   ├── chat.module.ts
│   │   │   ├── chat.controller.ts
│   │   │   ├── chat.service.ts
│   │   │   └── dto/
│   │   ├── notification/
│   │   │   ├── notification.module.ts
│   │   │   ├── notification.controller.ts
│   │   │   ├── notification.service.ts
│   │   │   └── dto/
│   │   ├── promotion/
│   │   │   ├── promotion.module.ts
│   │   │   ├── promotion.controller.ts
│   │   │   ├── promotion.service.ts
│   │   │   ├── referral.service.ts
│   │   │   ├── rewards.service.ts
│   │   │   └── dto/
│   │   ├── search/
│   │   │   ├── search.module.ts
│   │   │   ├── search.controller.ts
│   │   │   ├── search.service.ts
│   │   │   └── dto/
│   │   ├── geo/
│   │   │   ├── geo.module.ts
│   │   │   └── geo.service.ts
│   │   └── admin/
│   │       ├── admin.module.ts
│   │       ├── admin.controller.ts
│   │       ├── admin.service.ts
│   │       ├── dashboard.service.ts
│   │       ├── reports.service.ts
│   │       └── dto/
│   └── queue/
│       ├── queue.module.ts              # BullMQ module
│       └── processors/
│           ├── notification.processor.ts
│           └── payout.processor.ts
├── test/
│   ├── auth/
│   ├── user/
│   ├── ride/
│   ├── food/
│   └── ...
├── migrations/
├── nest-cli.json
├── tsconfig.json
├── tsconfig.build.json
├── package.json
└── .env.example
```

### Flutter Apps
```
grab_flutter/
├── packages/
│   └── shared/                  # Shared code across all apps
│       ├── lib/
│       │   ├── models/          # Data models
│       │   ├── services/        # API clients, WebSocket
│       │   ├── providers/       # State management (Riverpod)
│       │   ├── widgets/         # Shared UI widgets
│       │   ├── theme/           # App theme, colors, typography
│       │   ├── utils/           # Utilities, constants
│       │   └── routes/          # Route definitions
│       └── pubspec.yaml
├── apps/
│   ├── customer/                # Customer app
│   │   ├── lib/
│   │   │   ├── features/
│   │   │   │   ├── auth/
│   │   │   │   ├── home/
│   │   │   │   ├── ride/
│   │   │   │   ├── food/
│   │   │   │   ├── express/
│   │   │   │   ├── mart/
│   │   │   │   ├── hotel/
│   │   │   │   ├── wallet/
│   │   │   │   ├── chat/
│   │   │   │   ├── notifications/
│   │   │   │   └── profile/
│   │   │   ├── app.dart
│   │   │   └── main.dart
│   │   └── pubspec.yaml
│   ├── driver/                  # Driver app
│   │   ├── lib/
│   │   │   ├── features/
│   │   │   │   ├── auth/
│   │   │   │   ├── home/
│   │   │   │   ├── ride/
│   │   │   │   ├── delivery/
│   │   │   │   ├── earnings/
│   │   │   │   ├── chat/
│   │   │   │   └── profile/
│   │   │   ├── app.dart
│   │   │   └── main.dart
│   │   └── pubspec.yaml
│   ├── merchant/                # Merchant app
│   │   ├── lib/
│   │   │   ├── features/
│   │   │   │   ├── auth/
│   │   │   │   ├── dashboard/
│   │   │   │   ├── menu/
│   │   │   │   ├── orders/
│   │   │   │   ├── products/
│   │   │   │   ├── rooms/
│   │   │   │   ├── reports/
│   │   │   │   └── settings/
│   │   │   ├── app.dart
│   │   │   └── main.dart
│   │   └── pubspec.yaml
│   └── admin/                   # Admin app
│       ├── lib/
│       │   ├── features/
│       │   │   ├── auth/
│       │   │   ├── dashboard/
│       │   │   ├── users/
│       │   │   ├── merchants/
│       │   │   ├── drivers/
│       │   │   ├── orders/
│       │   │   ├── promotions/
│       │   │   ├── zones/
│       │   │   ├── reports/
│       │   │   └── settings/
│       │   ├── app.dart
│       │   └── main.dart
│       └── pubspec.yaml
└── pubspec.yaml                 # Workspace root
```

## Database Schema Design

### Core Entities (TypeORM)

```typescript
// user.entity.ts
@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ unique: true, nullable: true })
  phone: string;

  @Column({ unique: true, nullable: true })
  email: string;

  @Column({ name: 'password_hash', nullable: true })
  passwordHash: string;

  @Column({ name: 'full_name' })
  fullName: string;

  @Column({ name: 'avatar_url', nullable: true })
  avatarUrl: string;

  @Column({ type: 'enum', enum: UserRole })
  role: UserRole;

  @Column({ name: 'is_verified', default: false })
  isVerified: boolean;

  @Column({ name: 'is_active', default: true })
  isActive: boolean;

  @Column({ name: 'fcm_token', nullable: true })
  fcmToken: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @OneToOne(() => Driver, driver => driver.user)
  driver: Driver;

  @OneToOne(() => Merchant, merchant => merchant.user)
  merchant: Merchant;

  @OneToMany(() => Address, address => address.user)
  addresses: Address[];
}
```

## API Endpoints

All endpoints follow REST conventions under `/api/v1/`.

### Auth Module
- `POST /auth/register` — Register new user
- `POST /auth/login` — Login with email/password
- `POST /auth/login/otp` — Login with phone + OTP
- `POST /auth/otp/send` — Send OTP to phone
- `POST /auth/otp/verify` — Verify OTP code
- `POST /auth/refresh` — Refresh access token
- `POST /auth/logout` — Invalidate refresh token

### User Module
- `GET /users/me` — Get current user profile
- `PUT /users/me` — Update profile
- `GET /users/me/addresses` — List saved addresses
- `POST /users/me/addresses` — Add address
- `PUT /users/me/addresses/:id` — Update address
- `DELETE /users/me/addresses/:id` — Delete address

### Ride Module
- `POST /rides/request` — Create ride request
- `GET /rides/estimate` — Get fare estimate
- `GET /rides/:id` — Get ride details
- `POST /rides/:id/accept` — Driver accepts
- `POST /rides/:id/arrive` — Driver arrives at pickup
- `POST /rides/:id/start` — Start trip
- `POST /rides/:id/complete` — Complete trip
- `POST /rides/:id/cancel` — Cancel ride
- `GET /rides/history` — Ride history

### Food Module
- `GET /food/restaurants` — List restaurants (geo + filters)
- `GET /food/restaurants/:id` — Restaurant details
- `GET /food/restaurants/:id/menu` — Full menu
- `POST /food/orders` — Place order
- `GET /food/orders/:id` — Order details
- `POST /food/orders/:id/confirm` — Merchant confirms
- `POST /food/orders/:id/ready` — Ready for pickup
- `POST /food/orders/:id/pickup` — Delivery partner picks up
- `POST /food/orders/:id/deliver` — Delivered
- `POST /food/orders/:id/cancel` — Cancel order
- `GET /food/orders/history` — Order history

### Express Module
- `POST /express/orders` — Create delivery request
- `GET /express/estimate` — Price estimate
- `GET /express/orders/:id` — Order details
- `POST /express/orders/:id/accept` — Accept delivery
- `POST /express/orders/:id/pickup` — Mark picked up
- `POST /express/orders/:id/deliver` — Mark delivered
- `GET /express/orders/history` — History

### Mart Module
- `GET /mart/stores` — List stores
- `GET /mart/stores/:id` — Store details
- `GET /mart/stores/:id/products` — Products
- `POST /mart/orders` — Place order
- `GET /mart/orders/:id` — Order details
- `POST /mart/orders/:id/process` — Start picking
- `POST /mart/orders/:id/ready` — Ready
- `POST /mart/orders/:id/deliver` — Delivered
- `GET /mart/orders/history` — History

### Hotel Module
- `GET /hotels` — Search hotels
- `GET /hotels/:id` — Hotel details
- `GET /hotels/:id/rooms` — Available rooms
- `POST /hotels/bookings` — Create booking
- `GET /hotels/bookings/:id` — Booking details
- `PUT /hotels/bookings/:id` — Modify booking
- `DELETE /hotels/bookings/:id` — Cancel booking
- `GET /hotels/bookings/history` — History

### Payment Module
- `POST /payments/topup` — Top up wallet
- `GET /payments/wallet` — Wallet balance
- `GET /payments/wallet/transactions` — Transaction history
- `POST /payments/transfer` — Transfer to user
- `POST /payments/qr/pay` — QR payment
- `GET /payments/methods` — List payment methods
- `POST /payments/methods` — Add payment method
- `DELETE /payments/methods/:id` — Remove method

### Rating, Chat, Notification, Promotion, Search, Admin
(Similar REST endpoints as described in PRD)

## WebSocket Events

```
# Driver Location
driver:location:update  → { driverId, lat, lng, heading }
driver:status:change    → { driverId, status }

# Ride Tracking
ride:request:new        → { rideId, pickup, dropoff, fare }
ride:status:change      → { rideId, status, driverLocation }
ride:driver:matched     → { rideId, driver }

# Food Order Tracking
food:order:new          → { orderId, merchant, items }
food:order:status       → { orderId, status, eta }
food:delivery:location  → { orderId, lat, lng }

# Chat
chat:message:new        → { conversationId, message }
chat:message:read       → { conversationId, messageId }

# Notifications
notification:new        → { notification }
```

## Task Dependency Graph

```
001 ─────────────────────────────────────────────────┐
(Foundation: NestJS + DB + Auth)                     │
  │                                                  │
  ├──▶ 002 (Payments)                                │
  ├──▶ 003 (Ride)                                    │
  ├──▶ 004 (Food)                                    │
  ├──▶ 005 (Express)                                 │
  ├──▶ 006 (Mart)                                    │
  ├──▶ 007 (Hotel)                                   │
  ├──▶ 008 (Shared: Chat/Notify/Rating/Promo/Geo)   │
  │                                                  │
  │    ┌─────────────────────────────────┐           │
  │    ▼                                 ▼           │
  │  009 (Admin) ◀── 002-008                          │
  │    │                                              │
  │    ▼                                              │
  ├──▶ 010 (Customer App) ◀── 002-008                │
  ├──▶ 011 (Driver App) ◀── 003-006                 │
  ├──▶ 012 (Merchant App) ◀── 004, 006, 007         │
  └──▶ 013 (Admin App) ◀── 009                      │
```
