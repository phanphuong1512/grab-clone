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
│                     Go Backend (API Gateway)                    │
│                    ┌──────┴──────┐                              │
│                    │  HTTP Mux   │  ┌─────────────────┐         │
│                    │  + WebSocket│  │   Middleware     │         │
│                    └──────┬──────┘  │ - Auth (JWT)    │         │
│                           │         │ - Rate Limit    │         │
│       ┌───────────────────┼─────────│ - Logging       │         │
│       │                   │         │ - CORS          │         │
│  ┌────┴────┐  ┌───────────┴──────┐  │ - Validation    │         │
│  │  Auth   │  │   Service Layer  │  └─────────────────┘         │
│  │ Service │  │  (Ride/Food/     │                              │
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
│    │PostgreSQL │ │  Redis  │ │ NATS/     │                     │
│    │ + PostGIS │ │ Cluster │ │ Redis     │                     │
│    │           │ │         │ │ Streams   │                     │
│    └───────────┘ └─────────┘ └───────────┘                     │
└─────────────────────────────────────────────────────────────────┘
```

## Technology Choices

| Component | Technology | Rationale |
|-----------|-----------|-----------|
| Mobile Apps | Flutter 3.x + Dart | Single codebase for iOS/Android, rich widget library |
| Backend | Go 1.22+ with chi router | High performance, excellent concurrency, small memory footprint |
| Database | PostgreSQL 16 + PostGIS 3.4 | ACID compliance, geospatial queries, JSON support |
| Cache | Redis 7 | Caching, pub/sub, rate limiting, session store |
| Message Queue | Redis Streams | Lightweight, no extra infra, sufficient for initial scale |
| Real-time | WebSocket (gorilla/websocket) | Bidirectional for location tracking, order status, chat |
| Auth | JWT (access + refresh) + OTP | Stateless auth with phone verification |
| Maps | Google Maps SDK (Flutter) + Maps JavaScript API | Mature SDK, geocoding, routing, places |
| File Storage | Local filesystem → S3-compatible | Driver docs, merchant photos, chat attachments |
| Logging | zerolog (structured JSON) | High performance structured logging |
| Migrations | golang-migrate | Version-controlled DB migrations |
| Validation | go-playground/validator | Struct validation with custom rules |
| Testing | Go testing + testify | Standard testing with assertion library |

## Project Structure

### Go Backend
```
grab-backend/
├── cmd/
│   └── server/
│       └── main.go              # Entry point, service wiring
├── internal/
│   ├── config/
│   │   └── config.go            # App configuration
│   ├── middleware/
│   │   ├── auth.go              # JWT authentication
│   │   ├── ratelimit.go         # Rate limiting
│   │   ├── logger.go            # Request logging
│   │   └── cors.go              # CORS configuration
│   ├── database/
│   │   ├── postgres.go          # PostgreSQL connection pool
│   │   ├── redis.go             # Redis client
│   │   └── migrations/          # SQL migration files
│   ├── models/                  # Domain models
│   │   ├── user.go
│   │   ├── driver.go
│   │   ├── merchant.go
│   │   ├── ride.go
│   │   ├── food.go
│   │   ├── express.go
│   │   ├── mart.go
│   │   ├── hotel.go
│   │   ├── payment.go
│   │   ├── rating.go
│   │   ├── promotion.go
│   │   ├── chat.go
│   │   └── notification.go
│   ├── handlers/                # HTTP handlers (per domain)
│   │   ├── auth/
│   │   ├── user/
│   │   ├── ride/
│   │   ├── food/
│   │   ├── express/
│   │   ├── mart/
│   │   ├── hotel/
│   │   ├── payment/
│   │   ├── rating/
│   │   ├── promotion/
│   │   ├── chat/
│   │   ├── notification/
│   │   ├── search/
│   │   └── admin/
│   ├── services/                # Business logic (per domain)
│   │   ├── auth/
│   │   ├── user/
│   │   ├── ride/
│   │   ├── food/
│   │   ├── express/
│   │   ├── mart/
│   │   ├── hotel/
│   │   ├── payment/
│   │   ├── rating/
│   │   ├── promotion/
│   │   ├── chat/
│   │   ├── notification/
│   │   ├── search/
│   │   └── admin/
│   ├── repository/              # Data access layer (per domain)
│   │   ├── auth/
│   │   ├── user/
│   │   ├── ride/
│   │   ├── food/
│   │   ├── express/
│   │   ├── mart/
│   │   ├── hotel/
│   │   ├── payment/
│   │   ├── rating/
│   │   ├── promotion/
│   │   ├── chat/
│   │   ├── notification/
│   │   ├── search/
│   │   └── admin/
│   ├── ws/                      # WebSocket hub and handlers
│   │   ├── hub.go
│   │   ├── client.go
│   │   └── handlers.go
│   └── utils/                   # Shared utilities
│       ├── errors.go
│       ├── response.go
│       ├── validator.go
│       └── geo.go
├── go.mod
├── go.sum
└── Makefile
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

### Core Tables
```sql
-- Users (all roles)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(255) UNIQUE,
    password_hash VARCHAR(255),
    full_name VARCHAR(255) NOT NULL,
    avatar_url VARCHAR(500),
    role VARCHAR(20) NOT NULL CHECK (role IN ('customer', 'driver', 'delivery_partner', 'merchant', 'admin')),
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    fcm_token VARCHAR(500),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Drivers & Delivery Partners
CREATE TABLE drivers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    driver_type VARCHAR(20) NOT NULL CHECK (driver_type IN ('ride', 'delivery', 'both')),
    status VARCHAR(20) DEFAULT 'offline' CHECK (status IN ('offline', 'online', 'busy', 'suspended')),
    current_location GEOGRAPHY(POINT, 4326),
    rating DECIMAL(3,2) DEFAULT 5.00,
    total_trips INT DEFAULT 0,
    total_earnings DECIMAL(12,2) DEFAULT 0.00,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID REFERENCES drivers(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('car', 'motorcycle', 'bicycle', 'van')),
    make VARCHAR(100),
    model VARCHAR(100),
    year INT,
    color VARCHAR(50),
    plate_number VARCHAR(20) NOT NULL,
    is_default BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE driver_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID REFERENCES drivers(id) ON DELETE CASCADE,
    doc_type VARCHAR(50) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    expiry_date DATE,
    reviewed_by UUID REFERENCES users(id),
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Merchants (Restaurants/Stores/Hotels)
CREATE TABLE merchants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    merchant_type VARCHAR(20) NOT NULL CHECK (merchant_type IN ('restaurant', 'store', 'hotel')),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    address VARCHAR(500),
    location GEOGRAPHY(POINT, 4326),
    phone VARCHAR(20),
    email VARCHAR(255),
    logo_url VARCHAR(500),
    cover_url VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 5.00,
    total_orders INT DEFAULT 0,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    operating_hours JSONB,
    bank_details JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Addresses
CREATE TABLE addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    label VARCHAR(50),
    address VARCHAR(500) NOT NULL,
    location GEOGRAPHY(POINT, 4326) NOT NULL,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Ride Tables
```sql
CREATE TABLE ride_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES users(id),
    driver_id UUID REFERENCES drivers(id),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'matched', 'arrived', 'in_progress', 'completed', 'cancelled')),
    ride_type VARCHAR(20) NOT NULL,
    pickup_location GEOGRAPHY(POINT, 4326) NOT NULL,
    pickup_address VARCHAR(500),
    dropoff_location GEOGRAPHY(POINT, 4326) NOT NULL,
    dropoff_address VARCHAR(500),
    stops JSONB,
    estimated_fare DECIMAL(10,2),
    actual_fare DECIMAL(10,2),
    distance_km DECIMAL(8,2),
    duration_min INT,
    surge_multiplier DECIMAL(3,2) DEFAULT 1.00,
    payment_method VARCHAR(20),
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    matched_at TIMESTAMPTZ,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ
);

CREATE TABLE ride_trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ride_request_id UUID REFERENCES ride_requests(id),
    customer_id UUID REFERENCES users(id),
    driver_id UUID REFERENCES drivers(id),
    route GEOGRAPHY(LINESTRING, 4326),
    fare_breakdown JSONB,
    total_fare DECIMAL(10,2),
    payment_status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Food Tables
```sql
CREATE TABLE menus (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE menu_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_id UUID REFERENCES menus(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id UUID REFERENCES menu_categories(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    image_url VARCHAR(500),
    is_available BOOLEAN DEFAULT TRUE,
    preparation_time_min INT,
    dietary_tags JSONB,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE menu_item_variants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_id UUID REFERENCES menu_items(id) ON DELETE CASCADE,
    group_name VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    price_modifier DECIMAL(10,2) DEFAULT 0.00,
    is_available BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0
);

CREATE TABLE food_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES users(id),
    merchant_id UUID REFERENCES merchants(id),
    delivery_partner_id UUID REFERENCES drivers(id),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'preparing', 'ready', 'picked_up', 'on_the_way', 'delivered', 'cancelled')),
    delivery_address VARCHAR(500),
    delivery_location GEOGRAPHY(POINT, 4326),
    subtotal DECIMAL(10,2) NOT NULL,
    delivery_fee DECIMAL(10,2) DEFAULT 0.00,
    platform_fee DECIMAL(10,2) DEFAULT 0.00,
    discount DECIMAL(10,2) DEFAULT 0.00,
    tip DECIMAL(10,2) DEFAULT 0.00,
    total DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(20),
    payment_status VARCHAR(20) DEFAULT 'pending',
    promo_code VARCHAR(50),
    special_instructions TEXT,
    estimated_delivery_time TIMESTAMPTZ,
    is_group_order BOOLEAN DEFAULT FALSE,
    group_order_id UUID,
    scheduled_at TIMESTAMPTZ,
    photo_proof_url VARCHAR(500),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    confirmed_at TIMESTAMPTZ,
    ready_at TIMESTAMPTZ,
    picked_up_at TIMESTAMPTZ,
    delivered_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ
);

CREATE TABLE food_order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES food_orders(id) ON DELETE CASCADE,
    menu_item_id UUID REFERENCES menu_items(id),
    name VARCHAR(255) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    variant_selections JSONB,
    special_instructions TEXT,
    subtotal DECIMAL(10,2) NOT NULL
);
```

### Express, Mart, Hotel, Payment, Rating, Promotion Tables
(Detailed in migration files — similar structure with service-specific fields)

## API Design

### REST API Endpoints (v1)

```
# Auth
POST   /api/v1/auth/register
POST   /api/v1/auth/login
POST   /api/v1/auth/login/otp
POST   /api/v1/auth/otp/send
POST   /api/v1/auth/otp/verify
POST   /api/v1/auth/refresh
POST   /api/v1/auth/logout

# Users
GET    /api/v1/users/me
PUT    /api/v1/users/me
GET    /api/v1/users/me/addresses
POST   /api/v1/users/me/addresses
PUT    /api/v1/users/me/addresses/:id
DELETE /api/v1/users/me/addresses/:id

# Drivers
POST   /api/v1/drivers/register
GET    /api/v1/drivers/me
PUT    /api/v1/drivers/me/location
PUT    /api/v1/drivers/me/status
GET    /api/v1/drivers/me/earnings
GET    /api/v1/drivers/me/trips
POST   /api/v1/drivers/me/documents
GET    /api/v1/drivers/me/vehicles
POST   /api/v1/drivers/me/vehicles

# Rides
POST   /api/v1/rides/request
GET    /api/v1/rides/:id
POST   /api/v1/rides/:id/accept
POST   /api/v1/rides/:id/arrive
POST   /api/v1/rides/:id/start
POST   /api/v1/rides/:id/complete
POST   /api/v1/rides/:id/cancel
GET    /api/v1/rides/estimate
GET    /api/v1/rides/history

# Food
GET    /api/v1/food/restaurants
GET    /api/v1/food/restaurants/:id
GET    /api/v1/food/restaurants/:id/menu
POST   /api/v1/food/orders
GET    /api/v1/food/orders/:id
POST   /api/v1/food/orders/:id/confirm
POST   /api/v1/food/orders/:id/ready
POST   /api/v1/food/orders/:id/pickup
POST   /api/v1/food/orders/:id/deliver
POST   /api/v1/food/orders/:id/cancel
GET    /api/v1/food/orders/history

# Express
POST   /api/v1/express/orders
GET    /api/v1/express/orders/:id
POST   /api/v1/express/orders/:id/accept
POST   /api/v1/express/orders/:id/pickup
POST   /api/v1/express/orders/:id/deliver
GET    /api/v1/express/estimate
GET    /api/v1/express/orders/history

# Mart
GET    /api/v1/mart/stores
GET    /api/v1/mart/stores/:id
GET    /api/v1/mart/stores/:id/products
POST   /api/v1/mart/orders
GET    /api/v1/mart/orders/:id
POST   /api/v1/mart/orders/:id/process
POST   /api/v1/mart/orders/:id/ready
POST   /api/v1/mart/orders/:id/deliver
GET    /api/v1/mart/orders/history

# Hotel
GET    /api/v1/hotels
GET    /api/v1/hotels/:id
GET    /api/v1/hotels/:id/rooms
POST   /api/v1/hotels/bookings
GET    /api/v1/hotels/bookings/:id
PUT    /api/v1/hotels/bookings/:id
DELETE /api/v1/hotels/bookings/:id
GET    /api/v1/hotels/bookings/history

# Payments
POST   /api/v1/payments/topup
GET    /api/v1/payments/wallet
GET    /api/v1/payments/wallet/transactions
POST   /api/v1/payments/transfer
POST   /api/v1/payments/qr/pay
GET    /api/v1/payments/methods
POST   /api/v1/payments/methods
DELETE /api/v1/payments/methods/:id

# Ratings
POST   /api/v1/ratings
GET    /api/v1/ratings/:target_type/:target_id

# Chat
GET    /api/v1/chat/conversations
GET    /api/v1/chat/conversations/:id/messages
POST   /api/v1/chat/conversations/:id/messages
WS     /api/v1/chat/ws

# Notifications
GET    /api/v1/notifications
PUT    /api/v1/notifications/:id/read
PUT    /api/v1/notifications/read-all
GET    /api/v1/notifications/preferences
PUT    /api/v1/notifications/preferences

# Search
GET    /api/v1/search/restaurants
GET    /api/v1/search/stores
GET    /api/v1/search/hotels
GET    /api/v1/search/products

# Admin
GET    /api/v1/admin/dashboard
GET    /api/v1/admin/users
GET    /api/v1/admin/merchants
POST   /api/v1/admin/merchants/:id/verify
GET    /api/v1/admin/drivers
POST   /api/v1/admin/drivers/:id/verify
GET    /api/v1/admin/orders
GET    /api/v1/admin/promotions
POST   /api/v1/admin/promotions
GET    /api/v1/admin/zones
POST   /api/v1/admin/zones
GET    /api/v1/admin/reports/:type
GET    /api/v1/admin/support-tickets
PUT    /api/v1/admin/support-tickets/:id

# Promotions
GET    /api/v1/promotions
POST   /api/v1/promotions/apply
GET    /api/v1/promotions/referral
POST   /api/v1/promotions/referral/claim

# WebSocket
WS     /api/v1/ws/tracking/:order_id
WS     /api/v1/ws/driver/location
```

## Real-time Architecture

```
Flutter App  ──WebSocket──▶  Go WebSocket Hub
                                   │
                        ┌──────────┼──────────┐
                        ▼          ▼          ▼
                   Location    Order       Chat
                   Updates     Status      Messages
                        │          │          │
                        ▼          ▼          ▼
                   Redis Pub/Sub ◀────── Redis Streams
                        │
                        ▼
                   PostgreSQL (persist)
```

## Task Dependency Graph

```
001 ─────────────────────────────────────────────────┐
(Foundation)                                         │
  │                                                  │
  ├──▶ 003 (Ride) ──────────────────────┐            │
  ├──▶ 004 (Food) ──────────────────┐   │            │
  ├──▶ 005 (Express) ───────────┐   │   │            │
  ├──▶ 006 (Mart) ──────────┐   │   │   │            │
  ├──▶ 007 (Hotel) ─────┐   │   │   │   │            │
  ├──▶ 002 (Payments)   │   │   │   │   │            │
  ├──▶ 008 (Shared)     │   │   │   │   │            │
  │                     │   │   │   │   │            │
  │    ┌────────────────┘   │   │   │   │            │
  │    ▼                    ▼   ▼   ▼   ▼            │
  │  009 (Admin) ◀────────────────────────           │
  │    │                                              │
  │    ▼                                              │
  ├──▶ 010 (Customer App) ◀── all services            │
  ├──▶ 011 (Driver App) ◀── 003, 004, 005, 006      │
  ├──▶ 012 (Merchant App) ◀── 004, 006, 007         │
  └──▶ 013 (Admin App) ◀── 009                       │
```
