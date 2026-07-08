# PRD: Grab Super-App Clone

## Metadata
- **Name:** grab-superapp
- **Status:** approved
- **Date:** 2026-07-07
- **Type:** Enterprise (Full Super-App)
- **Tech Stack:** Flutter (mobile) + NestJS (backend) + PostgreSQL + Redis + PostGIS

---

## 1. Overview

Build a complete Grab super-app clone with all 6 core services: **GrabRide**, **GrabFood**, **GrabExpress**, **GrabMart**, **GrabPay**, and **GrabHotel**. The platform consists of:

- **4 Flutter mobile apps** (Customer, Driver, Merchant, Admin)
- **NestJS backend** (TypeScript) with modular architecture
- **PostgreSQL** (transactional data + PostGIS for geo)
- **Redis** (caching, pub/sub, sessions, rate limiting)

---

## 2. User Roles

### 2.1 Customer (Rider/Passenger)
- Registers via phone number + OTP or email/password
- Can use ALL services (ride, food, express, mart, pay, hotel)
- Manages profile, addresses, payment methods, order history
- Rates drivers, merchants, delivery partners

### 2.2 Driver (Ride-Hailing)
- Registers with vehicle info + documents (license, insurance, registration)
- Background check / verification workflow
- Accepts ride requests, navigates to pickup, completes trips
- Views earnings, trip history, ratings

### 2.3 Delivery Partner (Food/Express/Mart)
- Registers with vehicle info (motorcycle/bicycle/car) + documents
- Accepts delivery requests, picks up orders, delivers
- Can serve GrabFood, GrabExpress, and GrabMart orders
- Views earnings, delivery history, ratings

### 2.4 Merchant (Restaurant/Store)
- Registers business with documents (business license, menu, store photos)
- Manages menu/items, pricing, availability, operating hours
- Receives and processes orders, marks orders ready
- Views revenue reports, order history, ratings

### 2.5 Admin (Platform Operator)
- Manages all users, merchants, drivers, delivery partners
- Approves/rejects merchant and driver registrations
- Views platform analytics, revenue, reports
- Manages promotions, pricing, zones, system configuration

---

## 3. Service Modules

### 3.1 GrabRide (Ride-Hailing)

#### Customer Features
- **Location Selection:** Set pickup and dropoff via map pin or address search
- **Ride Types:** Economy, Standard, Premium, XL/6-seater, Bike (xe om)
- **Price Estimation:** Show estimated fare before booking (surge pricing)
- **Real-time Tracking:** Track driver location on map in real-time
- **ETA Display:** Show estimated time of arrival for pickup and dropoff
- **Driver Info:** View driver name, photo, rating, vehicle details, plate number
- **In-ride Navigation:** Turn-by-turn route display
- **SOS/Emergency:** Emergency button with location sharing
- **Ride History:** Full trip history with receipts
- **Rating & Review:** Rate driver after trip (1-5 stars + comments)
- **Fare Split:** Split fare with other passengers
- **Scheduled Rides:** Book rides in advance (up to 7 days)
- **Multi-stop:** Add multiple stops to a trip
- **Favorite Locations:** Save home, work, and custom locations
- **Promo Codes:** Apply promotional discounts
- **Lost & Found:** Report items left in vehicle

#### Driver Features
- **Go Online/Offline:** Toggle availability status
- **Ride Request:** Receive ride requests with pickup/dropoff, fare estimate, distance
- **Accept/Reject:** Accept or decline within timeout (15 seconds)
- **Navigation:** Integrated map navigation to pickup and dropoff
- **Trip Management:** Start trip, add stops, end trip
- **Earnings Dashboard:** Daily/weekly/monthly earnings summary
- **Trip History:** Detailed trip history
- **Rating:** View customer ratings and feedback
- **Document Management:** Upload/update license, insurance, registration
- **Vehicle Management:** Add/edit vehicle details
- **Heat Map:** View high-demand areas
- **Quest/Bonus:** Track bonus targets (e.g., complete 10 trips for extra $20)
- **Chat/Call Customer:** In-app messaging and masked phone calls

#### Matching Algorithm
- Nearest available driver matching
- Consider driver rating, acceptance rate, vehicle type
- Surge pricing zones during high demand
- Driver queue system at airports/hotels

### 3.2 GrabFood (Food Delivery)

#### Customer Features
- **Restaurant Discovery:** Browse restaurants by location, cuisine, rating, promotions
- **Search:** Search restaurants and menu items by keyword
- **Filters:** Filter by cuisine, price range, rating, delivery fee, delivery time, dietary (halal, vegan, etc.)
- **Restaurant Profile:** View restaurant info, menu, photos, ratings, operating hours, delivery fee, estimated delivery time
- **Menu Browsing:** Browse menu categories and items
- **Item Customization:** Select variants, add-ons, special instructions (e.g., no onions)
- **Cart Management:** Add/remove items, adjust quantities, apply promo codes
- **Checkout:** Select delivery address, payment method, tip for driver, promo code
- **Order Tracking:** Real-time tracking of order status (confirmed → preparing → picked up → on the way → delivered)
- **Live Map:** Track delivery partner location on map
- **Order History:** View past orders with ability to reorder
- **Rating & Review:** Rate restaurant (food quality) and delivery partner separately
- **Favorites:** Save favorite restaurants and items
- **Reorder:** Quick reorder from past orders
- **Group Order:** Invite friends to add items to a shared cart
- **Scheduled Delivery:** Order for a future time
- **Promotions:** View and apply restaurant-specific and platform-wide promotions
- **Dietary Preferences:** Set dietary preferences for personalized recommendations

#### Delivery Partner Features
- **Order Request:** Receive delivery request with restaurant, distance, estimated earnings
- **Accept/Reject:** Accept or decline delivery request
- **Pickup Navigation:** Navigate to restaurant
- **Order Status:** Mark as arrived at restaurant, picked up, en route to customer
- **Delivery Navigation:** Navigate to customer's delivery address
- **Photo Proof:** Take photo of delivered order
- **Earnings:** View per-delivery earnings and tips
- **Batch Orders:** Handle multiple pickups/deliveries in one route
- **Chat/Call:** Contact customer and restaurant

#### Merchant (Restaurant) Features
- **Menu Management:** Create/edit menu with categories, items, photos, descriptions, prices
- **Item Variants:** Configure sizes, add-ons, toppings with individual pricing
- **Availability Toggle:** Mark items as available/unavailable (86'd)
- **Operating Hours:** Set daily operating hours and special hours/holidays
- **Order Management:** View incoming orders with item details and special instructions
- **Accept/Reject Orders:** Accept or reject orders with reason (e.g., too busy, item unavailable)
- **Preparation Time:** Set estimated preparation time per order
- **Order Status Updates:** Update order status (confirmed → preparing → ready for pickup)
- **Print Order:** Print order ticket for kitchen (via connected printer)
- **Revenue Dashboard:** Daily/weekly/monthly revenue, order count, average order value
- **Ratings & Reviews:** View and respond to customer reviews
- **Promotions:** Create restaurant-specific promotions (discounts, free delivery, combos)
- **Store Settings:** Update store info, photos, address, bank details
- **Insights:** View popular items, peak hours, customer demographics

### 3.3 GrabExpress (Parcel Delivery)

#### Customer Features
- **Send Parcel:** Enter pickup and dropoff addresses, parcel details (size, weight, type)
- **Parcel Types:** Document, small package, medium package, large package, fragile
- **Price Estimation:** Get instant price quote based on distance and parcel size
- **Real-time Tracking:** Track parcel delivery in real-time on map
- **Delivery Status:** View status updates (requested → assigned → picked up → in transit → delivered)
- **Photo Proof:** View photo of delivered parcel
- **Insurance:** Optional parcel insurance for valuable items
- **Multiple Parcels:** Send multiple parcels in one order
- **Scheduled Pickup:** Schedule parcel pickup for a specific time
- **Cash on Delivery (COD):** Collect payment from recipient on delivery
- **Delivery History:** View past deliveries with receipts
- **Rate Delivery Partner:** Rate after delivery

#### Delivery Partner Features
- Same base features as GrabFood delivery partner
- **COD Collection:** Collect cash from recipient and remit to platform
- **Signature Capture:** Capture recipient's digital signature
- **Package Inspection:** Note package condition at pickup

### 3.4 GrabMart (Grocery & Retail)

#### Customer Features
- **Store Discovery:** Browse stores by category (grocery, pharmacy, convenience, pet shop, etc.)
- **Store Categories:** Supermarket, minimarket, pharmacy, pet store, baby & kids, health & beauty, electronics
- **Product Browsing:** Browse products by category within a store
- **Search:** Search products across stores
- **Product Details:** View product info, price, weight, images, availability
- **Cart Management:** Add/remove products, adjust quantities
- **Substitutions:** Set substitution preferences for out-of-stock items
- **Checkout:** Select delivery address, time slot, payment method
- **Delivery Slots:** Choose preferred delivery time window
- **Order Tracking:** Real-time order and delivery tracking
- **Reorder:** Quick reorder from past purchases
- **Price Comparison:** Compare prices across stores

#### Store Merchant Features
- **Product Catalog Management:** Add/edit products with categories, prices, images, descriptions
- **Inventory Management:** Track stock levels, mark items out of stock
- **Order Processing:** Receive orders, pick and pack items, mark ready
- **Substitution Management:** Suggest substitutions for out-of-stock items
- **Operating Hours & Delivery Slots:** Configure store hours and available delivery windows

### 3.5 GrabPay (Digital Wallet & Payments)

#### Customer Features
- **Wallet Top-up:** Add money via bank transfer, credit/debit card, cash at convenience store
- **Balance View:** Check current wallet balance
- **Pay:** Pay for all Grab services using wallet balance
- **Transfer:** Send money to other GrabPay users
- **QR Payment:** Scan QR code to pay at physical merchants
- **Payment History:** Full transaction history with filters
- **Auto-reload:** Automatically top up when balance falls below threshold
- **Credit/Debit Card Management:** Add/remove payment cards
- **GrabPay Card:** Virtual card for online purchases
- **Promotions:** Cashback, discounts, rewards points
- **Rewards Points:** Earn and redeem points on transactions
- **Bill Splitting:** Split bills with friends
- **Recurring Payments:** Set up recurring payments (subscriptions)
- **Refunds:** View and track refund status
- **Receipts:** Digital receipts for all transactions

#### Payment Processing
- **Multi-payment Methods:** Wallet, credit/debit card, cash, bank transfer, QR
- **Escrow:** Hold payments for services until completion
- **Auto-split:** Automatically split payments (e.g., platform fee + driver payout + merchant payout)
- **Currency Support:** Multi-currency with local conversion
- **PCI DSS Compliance:** Secure card data handling

### 3.6 GrabHotel (Accommodation Booking)

#### Customer Features
- **Hotel Search:** Search by location, dates, number of guests
- **Filters:** Filter by price, star rating, amenities, property type, guest rating
- **Hotel Profile:** View hotel info, photos, amenities, room types, policies, location on map
- **Room Selection:** Choose room type with price, bed type, capacity, included amenities
- **Booking:** Complete reservation with guest details and payment
- **Booking Management:** View, modify, or cancel bookings
- **Check-in/Check-out:** Digital check-in/check-out with QR code
- **Reviews:** Read and write hotel reviews
- **Favorites:** Save favorite hotels
- **Price Alerts:** Get notified when hotel prices drop
- **Loyalty Points:** Earn GrabRewards points on bookings

#### Hotel Merchant Features
- **Property Management:** Add/edit hotel info, photos, amenities
- **Room Management:** Configure room types, pricing, availability
- **Rate Management:** Set seasonal rates, promotional rates, last-minute deals
- **Booking Management:** View and manage incoming bookings
- **Calendar View:** Visual availability calendar
- **Revenue Reports:** Revenue analytics and occupancy rates

---

## 4. Cross-Cutting Features

### 4.1 Authentication & Authorization
- Phone number + OTP registration/login
- Email + password registration/login
- Social login (Google, Facebook, Apple)
- JWT token-based authentication with refresh tokens
- Role-based access control (RBAC)
- Multi-factor authentication (MFA) for sensitive operations
- Session management with device tracking
- Account deletion and data export (GDPR compliance)

### 4.2 Notifications
- Push notifications (Firebase Cloud Messaging / APNs)
- In-app notification center
- Notification preferences (per service, per type)
- Notification types: order updates, promotions, system alerts, driver arrival, payment confirmations
- SMS notifications for critical updates
- Email notifications for receipts and summaries

### 4.3 Chat & Communication
- In-app messaging between customer and driver/delivery partner
- In-app messaging between customer and merchant
- Masked phone calls (privacy-protected phone numbers)
- Chat history with auto-delete after retention period
- Message read receipts
- Predefined quick messages ("I'm here", "On my way", etc.)

### 4.4 Maps & Location
- Map display with real-time location tracking
- Geocoding / reverse geocoding (address ↔ coordinates)
- Route calculation and optimization
- ETA calculation with traffic data
- Geofencing for service zones
- Heat maps for demand visualization
- Place search / autocomplete
- Favorite locations (home, work, custom)

### 4.5 Ratings & Reviews
- 1-5 star rating system
- Written review with optional photos
- Separate ratings for different aspects (food quality, delivery speed, driver behavior)
- Rating moderation (flag inappropriate reviews)
- Aggregate ratings displayed on profiles
- Rating incentives (discount for leaving reviews)

### 4.6 Promotions & Marketing
- Promo codes (percentage off, fixed amount, free delivery)
- Referral program (invite friends, earn credits)
- Loyalty / rewards points system
- Campaign management (scheduled promotions)
- Targeted promotions (by user segment, location, behavior)
- Voucher management (issue, redeem, expire)
- Flash sales and limited-time offers

### 4.7 Payments & Billing
- Multi-payment method support (wallet, card, cash, bank transfer, QR)
- Automatic fare/price calculation
- Surge/dynamic pricing
- Invoice and receipt generation
- Refund processing
- Merchant and driver payout management
- Tax calculation and reporting
- Financial reconciliation

### 4.8 Admin & Analytics
- **Dashboard:** Real-time platform metrics (active users, orders, revenue)
- **User Management:** View, edit, suspend, ban users (all roles)
- **Merchant Management:** Approve/reject applications, manage listings
- **Driver Management:** Approve/reject applications, manage documents
- **Order Management:** View all orders, handle disputes, process refunds
- **Content Management:** Manage promotions, banners, announcements
- **Zone Management:** Define service zones, set zone-specific pricing
- **Reports:** Revenue reports, user growth, order volume, top merchants, top drivers
- **System Configuration:** Platform settings, fee structure, surge pricing rules
- **Audit Logs:** Track all admin actions
- **Support Ticket System:** Handle customer/driver/merchant support requests
- **Fraud Detection:** Flag suspicious activities (fake orders, payment fraud)

### 4.9 Geospatial & Mapping
- PostGIS for spatial queries (nearest driver, service zones, radius search)
- Geofencing for operational zones
- Polygon-based zone definitions
- Distance and duration calculation
- Route optimization for batch deliveries

---

## 5. Non-Functional Requirements

### 5.1 Performance
- API response time: < 200ms (p95)
- Real-time location updates: every 3-5 seconds
- Order matching: < 30 seconds
- Support 100K concurrent users (target)
- Database query: < 50ms (p95)

### 5.2 Security
- JWT with short-lived access tokens (15 min) + refresh tokens (7 days)
- Encrypted data at rest and in transit (TLS 1.3)
- PCI DSS compliance for card payments
- Rate limiting per user/IP
- Input validation and sanitization
- SQL injection and XSS prevention
- Secure file upload (driver docs, store photos)
- API key management for third-party integrations

### 5.3 Scalability
- Horizontal scaling of NestJS services behind load balancer
- Redis Cluster for caching and pub/sub
- Database read replicas
- Message queue (Redis Streams or NATS) for async processing
- CDN for static assets (images, documents)

### 5.4 Reliability
- 99.9% uptime target
- Graceful degradation during partial outages
- Circuit breaker pattern for external services
- Retry with exponential backoff
- Health check endpoints
- Database backups (daily + point-in-time recovery)

---

## 6. System Architecture

### 6.1 Backend Services (NestJS)
```
grab-backend/
├── src/
│   ├── modules/
│   │   ├── auth/          # Authentication & authorization
│   │   ├── user/          # User profile management
│   │   ├── driver/        # Driver management & matching
│   │   ├── merchant/      # Merchant/restaurant/store management
│   │   ├── ride/          # Ride-hailing service
│   │   ├── food/          # GrabFood orders & menu
│   │   ├── express/       # Parcel delivery service
│   │   ├── mart/          # Grocery/retail service
│   │   ├── payment/       # Payment processing & wallet
│   │   ├── hotel/         # Hotel booking service
│   │   ├── chat/          # Messaging service
│   │   ├── notification/  # Push, SMS, email notifications
│   │   ├── search/        # Search & discovery engine
│   │   ├── rating/        # Ratings & reviews
│   │   ├── promotion/     # Promotions & rewards
│   │   ├── admin/         # Admin management & analytics
│   │   └── geo/           # Geospatial & mapping service
│   ├── common/
│   │   ├── guards/        # Auth guard, role guard, rate limit guard
│   │   ├── interceptors/  # Logging, transform, timeout
│   │   ├── filters/       # Exception filters
│   │   ├── decorators/    # Custom decorators (CurrentUser, Roles)
│   │   ├── pipes/         # Validation pipes
│   │   └── dto/           # Shared DTOs
│   ├── config/            # Configuration module
│   ├── database/          # TypeORM entities, migrations, seeds
│   ├── redis/             # Redis module
│   ├── websocket/         # WebSocket gateway
│   └── main.ts            # Entry point
├── migrations/            # Database migrations
├── seeds/                 # Seed data
├── docs/                  # API documentation (Swagger)
├── nest-cli.json
├── tsconfig.json
└── package.json
```

### 6.2 Mobile Apps (Flutter)
```
grab-flutter/
├── packages/
│   ├── shared/           # Shared models, utils, widgets, themes
│   ├── customer/         # Customer app
│   ├── driver/           # Driver app
│   ├── merchant/         # Merchant app
│   └── admin/            # Admin app
```

### 6.3 Database Schema (PostgreSQL + PostGIS)
Key tables:
- `users` — All user accounts with role discriminator
- `drivers` — Driver-specific data, vehicle info, documents, status
- `delivery_partners` — Delivery partner data (can overlap with drivers)
- `merchants` — Restaurant/store profiles, operating hours, bank details
- `hotels` — Hotel profiles, room types, amenities
- `vehicles` — Vehicle details linked to drivers
- `documents` — Uploaded documents (license, insurance, business license)
- `addresses` — User saved addresses
- `ride_requests` — Active ride requests with pickup/dropoff (PostGIS geometry)
- `ride_trips` — Completed ride trips with route, fare, duration
- `food_orders` — GrabFood orders with items, status, totals
- `food_order_items` — Individual items in a food order
- `menus` — Restaurant menus with categories
- `menu_items` — Individual menu items with variants
- `menu_item_variants` — Item variants and add-ons
- `express_orders` — Parcel delivery orders
- `mart_orders` — Grocery orders
- `mart_order_items` — Individual items in a mart order
- `stores` — Mart stores with categories
- `products` — Products in mart stores
- `hotel_bookings` — Hotel reservations
- `hotel_rooms` — Room types per hotel
- `payments` — Payment transactions
- `wallets` — User wallet balances
- `wallet_transactions` — Wallet transaction history
- `payment_methods` — Saved payment methods (cards)
- `ratings` — Ratings and reviews
- `promotions` — Promotional campaigns
- `promo_codes` — Individual promo codes
- `referrals` — Referral tracking
- `notifications` — Notification log
- `chat_messages` — Chat message history
- `support_tickets` — Customer support tickets
- `audit_logs` — Admin audit trail
- `zones` — Service zones with polygon boundaries (PostGIS)
- `surge_zones` — Surge pricing areas

### 6.4 API Design
- RESTful API with versioning (`/api/v1/`)
- Swagger/OpenAPI documentation (auto-generated)
- WebSocket for real-time features (location tracking, order status, chat)
- GraphQL optional for complex queries (admin dashboard)

---

## 7. Delivery Order (End-to-End Flow)

### GrabFood Example Flow:
1. **Customer** opens app → browses restaurants → selects restaurant
2. **Customer** adds items to cart → customizes items → proceeds to checkout
3. **Customer** selects delivery address, payment method, applies promo → places order
4. **System** sends order to **Merchant** and starts matching **Delivery Partner**
5. **Merchant** receives order notification → accepts order → starts preparing food
6. **System** matches nearest available **Delivery Partner** → sends request
7. **Delivery Partner** accepts → navigates to restaurant → marks "arrived at restaurant"
8. **Merchant** marks order as "ready for pickup"
9. **Delivery Partner** picks up food → marks "picked up" → navigates to customer
10. **Customer** tracks delivery partner in real-time on map
11. **Delivery Partner** arrives → marks "delivered" → takes photo proof
12. **System** processes payment (deducts from wallet/card, pays merchant and delivery partner)
13. **Customer** rates restaurant and delivery partner
14. **System** sends notifications at each status change

---

## 8. Out of Scope (Future Phabel)
- Grab for Business (corporate accounts)
- GrabAds (advertising platform)
- GrabInsure (insurance products)
- GrabFin (lending/credit)
- GrabGifts (gift cards)
- Multi-language / i18n (initially English + Vietnamese)
- Offline mode for low-connectivity areas
- AR-based features
- Voice assistant integration
