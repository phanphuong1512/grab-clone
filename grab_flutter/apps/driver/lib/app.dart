import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/verification_status_screen.dart';
import 'features/chat/chat_screen.dart';
import 'features/delivery/batch_delivery_screen.dart';
import 'features/delivery/delivery_navigation_screen.dart';
import 'features/delivery/delivery_request_popup.dart';
import 'features/earnings/earnings_screen.dart';
import 'features/earnings/trip_history_screen.dart';
import 'features/home/driver_home_screen.dart';
import 'features/profile/document_upload_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/profile/vehicle_management_screen.dart';
import 'features/ride/ride_navigation_screen.dart';
import 'features/ride/ride_request_popup.dart';
import 'features/ride/ride_summary_screen.dart';

class GrabDriverApp extends StatelessWidget {
  const GrabDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Grab Driver',
      debugShowCheckedModeBanner: false,
      theme: _buildDarkTheme(),
      routerConfig: _router,
    );
  }

  ThemeData _buildDarkTheme() {
    const primaryGreen = Color(0xFF00B14F);
    const darkBackground = Color(0xFF121212);
    const surfaceDark = Color(0xFF1E1E1E);
    const cardDark = Color(0xFF2A2A2A);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primaryGreen,
        secondary: Color(0xFF00D45E),
        surface: surfaceDark,
        error: Color(0xFFFF4444),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
      ),
      scaffoldBackgroundColor: darkBackground,
      cardTheme: const CardThemeData(
        color: cardDark,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceDark,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/verification-status',
      builder: (context, state) => const VerificationStatusScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const DriverHomeScreen(),
    ),
    GoRoute(
      path: '/ride-request',
      builder: (context, state) => const RideRequestPopup(),
    ),
    GoRoute(
      path: '/ride-navigation',
      builder: (context, state) => const RideNavigationScreen(),
    ),
    GoRoute(
      path: '/ride-summary',
      builder: (context, state) => const RideSummaryScreen(),
    ),
    GoRoute(
      path: '/delivery-request',
      builder: (context, state) => const DeliveryRequestPopup(),
    ),
    GoRoute(
      path: '/delivery-navigation',
      builder: (context, state) => const DeliveryNavigationScreen(),
    ),
    GoRoute(
      path: '/batch-delivery',
      builder: (context, state) => const BatchDeliveryScreen(),
    ),
    GoRoute(
      path: '/earnings',
      builder: (context, state) => const EarningsScreen(),
    ),
    GoRoute(
      path: '/trip-history',
      builder: (context, state) => const TripHistoryScreen(),
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) => const ChatScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/vehicle-management',
      builder: (context, state) => const VehicleManagementScreen(),
    ),
    GoRoute(
      path: '/document-upload',
      builder: (context, state) => const DocumentUploadScreen(),
    ),
  ],
);
