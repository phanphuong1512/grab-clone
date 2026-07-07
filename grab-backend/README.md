# Grab Super-App Backend

NestJS backend for the Grab Super-App platform.

## Project Structure

```
grab-backend/
├── src/
│   ├── config/                    # Configuration module
│   │   ├── config.module.ts
│   │   └── config.schema.ts       # Joi validation for env vars
│   │
│   ├── database/                  # Database module
│   │   ├── database.module.ts     # TypeORM configuration
│   │   └── entities/              # TypeORM entities
│   │       ├── user.entity.ts
│   │       ├── driver.entity.ts
│   │       ├── vehicle.entity.ts
│   │       ├── driver-document.entity.ts
│   │       ├── merchant.entity.ts
│   │       ├── address.entity.ts
│   │       ├── refresh-token.entity.ts
│   │       └── index.ts
│   │
│   ├── redis/                     # Redis module
│   │   ├── redis.module.ts
│   │   └── redis.service.ts
│   │
│   ├── common/                    # Shared utilities
│   │   ├── guards/
│   │   │   ├── jwt-auth.guard.ts
│   │   │   └── roles.guard.ts
│   │   ├── decorators/
│   │   │   ├── current-user.decorator.ts
│   │   │   └── roles.decorator.ts
│   │   ├── filters/
│   │   │   └── http-exception.filter.ts
│   │   ├── interceptors/
│   │   │   └── transform.interceptor.ts
│   │   └── dto/
│   │       └── pagination.dto.ts
│   │
│   ├── modules/
│   │   ├── auth/                  # Authentication module
│   │   │   ├── auth.module.ts
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── auth.service.spec.ts
│   │   │   ├── strategies/
│   │   │   │   ├── jwt.strategy.ts
│   │   │   │   └── jwt-refresh.strategy.ts
│   │   │   └── dto/
│   │   │       ├── register.dto.ts
│   │   │       ├── login.dto.ts
│   │   │       ├── otp-send.dto.ts
│   │   │       ├── otp-verify.dto.ts
│   │   │       ├── refresh-token.dto.ts
│   │   │       └── token-response.dto.ts
│   │   │
│   │   └── user/                  # User module
│   │       ├── user.module.ts
│   │       ├── user.controller.ts
│   │       ├── user.service.ts
│   │       ├── user.service.spec.ts
│   │       └── dto/
│   │           ├── update-profile.dto.ts
│   │           ├── create-address.dto.ts
│   │           └── update-address.dto.ts
│   │
│   ├── websocket/                 # WebSocket module
│   │   ├── websocket.module.ts
│   │   └── websocket.gateway.ts
│   │
│   ├── app.module.ts
│   └── main.ts
│
└── test/                          # E2E tests
```

## Features

### Authentication
- Email/password registration and login
- OTP-based authentication (phone)
- JWT access tokens (15 min) and refresh tokens (7 days)
- Token refresh and logout

### User Management
- User profile CRUD
- Address management (multiple addresses per user)

### Real-time Communication
- WebSocket gateway with JWT authentication
- Room-based messaging
- User-specific notifications

### Database Entities
- **User**: Customer, driver, delivery partner, merchant, admin roles
- **Driver**: Driver profiles with location, rating, earnings
- **Vehicle**: Vehicle information for drivers
- **DriverDocument**: Document verification system
- **Merchant**: Business profiles (restaurants, stores, hotels)
- **Address**: User addresses with geolocation
- **RefreshToken**: Token management for authentication

## Environment Variables

Create a `.env` file in the root directory:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASS=postgres
DB_NAME=grab_db

REDIS_HOST=localhost
REDIS_PORT=6379

JWT_SECRET=your-jwt-secret
JWT_EXPIRY=15m
JWT_REFRESH_SECRET=your-refresh-secret
JWT_REFRESH_EXPIRY=7d

OTP_EXPIRY_MINUTES=5
PORT=3000
```

## API Documentation

Swagger UI is available at: `http://localhost:3000/api/docs`

### Auth Endpoints
- `POST /auth/register` - Register new user
- `POST /auth/login` - Login with email/password
- `POST /auth/login/otp` - Login with OTP
- `POST /auth/otp/send` - Send OTP to phone
- `POST /auth/otp/verify` - Verify OTP
- `POST /auth/refresh` - Refresh access token
- `POST /auth/logout` - Logout (requires auth)

### User Endpoints
- `GET /users/me` - Get current user profile
- `PUT /users/me` - Update profile
- `GET /users/me/addresses` - List addresses
- `POST /users/me/addresses` - Create address
- `PUT /users/me/addresses/:id` - Update address
- `DELETE /users/me/addresses/:id` - Delete address

### Health Check
- `GET /health` - Server health check

## Running the Application

```bash
# Install dependencies
npm install

# Run in development mode
npm run start:dev

# Build for production
npm run build

# Run production build
npm run start:prod

# Run tests
npm test

# Run tests with coverage
npm run test:cov
```

## Response Format

All API responses follow a standard envelope:

### Success Response
```json
{
  "success": true,
  "data": { ... }
}
```

### Error Response
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Error description",
    "details": { ... }
  }
}
```
