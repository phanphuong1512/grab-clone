import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/home/home_screen.dart';
import '../features/ride/ride_screen.dart';
import '../features/ride/ride_pickup_screen.dart';
import '../features/food/restaurant_list_screen.dart';
import '../features/chat/conversation_list_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/food/restaurant_detail_screen.dart';
import '../features/food/cart_screen.dart';
import '../features/food/checkout_screen.dart';
import '../features/food/order_tracking_screen.dart';
import '../features/ride/ride_tracking_screen.dart';
import '../features/hotel/hotel_detail_screen.dart';
import '../features/hotel/booking_screen.dart';
import '../features/wallet/wallet_screen.dart';
import '../features/activity/activity_screen.dart';

/// App route names for type-safe navigation
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String home = '/';
  static const String ride = '/ride';
  static const String ridePickup = '/ride/pickup';
  static const String rideTracking = '/ride/tracking';
  static const String rideHistory = '/ride/history';
  static const String food = '/food';
  static const String restaurantDetail = '/food/restaurant/:id';
  static const String menuItem = '/food/menu-item/:id';
  static const String cart = '/food/cart';
  static const String foodCheckout = '/food/checkout';
  static const String foodTracking = '/food/tracking';
  static const String foodHistory = '/food/history';
  static const String express = '/express';
  static const String expressTracking = '/express/tracking';
  static const String mart = '/mart';
  static const String storeDetail = '/mart/store/:id';
  static const String martCart = '/mart/cart';
  static const String martCheckout = '/mart/checkout';
  static const String hotel = '/hotel';
  static const String hotelDetail = '/hotel/detail/:id';
  static const String roomSelection = '/hotel/rooms/:id';
  static const String hotelBooking = '/hotel/booking';
  static const String wallet = '/wallet';
  static const String topUp = '/wallet/topup';
  static const String transactionHistory = '/wallet/transactions';
  static const String activity = '/activity';
  static const String chat = '/chat';
  static const String chatRoom = '/chat/:id';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String addresses = '/profile/addresses';
  static const String settings = '/profile/settings';
}

/// GoRouter provider for the app
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      // Shell route with bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return _MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.wallet,
            builder: (context, state) => const WalletScreen(),
          ),
          GoRoute(
            path: AppRoutes.activity,
            builder: (context, state) => const ActivityScreen(),
          ),
          GoRoute(
            path: AppRoutes.chat,
            builder: (context, state) => const ConversationListScreen(),
          ),
        ],
      ),

      // Auth routes
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) {
          final phoneNumber = state.uri.queryParameters['phone'] ?? '';
          return OtpScreen(phoneNumber: phoneNumber);
        },
      ),

      // Detail routes (no bottom nav)
      GoRoute(
        path: AppRoutes.restaurantDetail,
        builder: (context, state) {
          final restaurantId = state.pathParameters['id'] ?? '';
          return RestaurantDetailScreen(restaurantId: restaurantId);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.foodCheckout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.foodTracking,
        builder: (context, state) => const OrderTrackingScreen(),
      ),
      GoRoute(
        path: AppRoutes.rideTracking,
        builder: (context, state) => const RideTrackingScreen(),
      ),
      GoRoute(
        path: AppRoutes.hotelDetail,
        builder: (context, state) {
          final hotelId = state.pathParameters['id'] ?? '';
          return HotelDetailScreen(hotelId: hotelId);
        },
      ),
      GoRoute(
        path: AppRoutes.hotelBooking,
        builder: (context, state) => const BookingScreen(),
      ),
      GoRoute(
        path: AppRoutes.ride,
        builder: (context, state) => const RideScreen(),
      ),
      GoRoute(
        path: AppRoutes.ridePickup,
        builder: (context, state) => const RidePickupScreen(),
      ),
      GoRoute(
        path: AppRoutes.food,
        builder: (context, state) => const RestaurantListScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Notifications')),
        ),
      ),
    ],
  );
});

/// Main shell with bottom navigation bar
class _MainShell extends StatefulWidget {
  const _MainShell({required this.child});

  final Widget child;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;

  static const _tabs = [
    AppRoutes.home,
    AppRoutes.wallet,
    AppRoutes.activity,
    AppRoutes.chat,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          context.go(_tabs[index]);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00B14F),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Payment',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              label: Text('2'),
              child: Icon(Icons.chat_outlined),
            ),
            activeIcon: Badge(
              label: Text('2'),
              child: Icon(Icons.chat),
            ),
            label: 'Messages',
          ),
        ],
      ),
    );
  }
}
