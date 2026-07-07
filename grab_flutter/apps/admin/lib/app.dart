import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/admin_login_screen.dart';
import 'features/dashboard/admin_dashboard_screen.dart';
import 'features/users/user_list_screen.dart';
import 'features/users/user_detail_screen.dart';
import 'features/merchants/merchant_list_screen.dart';
import 'features/merchants/merchant_detail_screen.dart';
import 'features/drivers/driver_list_screen.dart';
import 'features/drivers/driver_detail_screen.dart';
import 'features/orders/order_list_screen.dart';
import 'features/orders/order_detail_screen.dart';
import 'features/promotions/promotion_list_screen.dart';
import 'features/promotions/promotion_form_screen.dart';
import 'features/promotions/promo_code_screen.dart';
import 'features/zones/zone_management_screen.dart';
import 'features/zones/zone_form_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/reports/report_detail_screen.dart';
import 'features/support/ticket_list_screen.dart';
import 'features/support/ticket_detail_screen.dart';
import 'features/settings/platform_settings_screen.dart';
import 'features/settings/audit_log_screen.dart';
import 'features/dashboard/admin_shell.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminSecondary = Color(0xFF16213E);
const _adminAccent = Color(0xFF0F3460);

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UserListScreen(),
          ),
          GoRoute(
            path: '/users/:userId',
            builder: (context, state) {
              final userId = state.pathParameters['userId'] ?? '';
              return UserDetailScreen(userId: userId);
            },
          ),
          GoRoute(
            path: '/merchants',
            builder: (context, state) => const MerchantListScreen(),
          ),
          GoRoute(
            path: '/merchants/:merchantId',
            builder: (context, state) {
              final merchantId = state.pathParameters['merchantId'] ?? '';
              return MerchantDetailScreen(merchantId: merchantId);
            },
          ),
          GoRoute(
            path: '/drivers',
            builder: (context, state) => const DriverListScreen(),
          ),
          GoRoute(
            path: '/drivers/:driverId',
            builder: (context, state) {
              final driverId = state.pathParameters['driverId'] ?? '';
              return DriverDetailScreen(driverId: driverId);
            },
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const AdminOrderListScreen(),
          ),
          GoRoute(
            path: '/orders/:orderId',
            builder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              return AdminOrderDetailScreen(orderId: orderId);
            },
          ),
          GoRoute(
            path: '/promotions',
            builder: (context, state) => const PromotionListScreen(),
          ),
          GoRoute(
            path: '/promotions/new',
            builder: (context, state) => const PromotionFormScreen(),
          ),
          GoRoute(
            path: '/promotions/:promoId',
            builder: (context, state) {
              final promoId = state.pathParameters['promoId'] ?? '';
              return PromotionFormScreen(promotionId: promoId);
            },
          ),
          GoRoute(
            path: '/promo-codes',
            builder: (context, state) => const PromoCodeScreen(),
          ),
          GoRoute(
            path: '/zones',
            builder: (context, state) => const ZoneManagementScreen(),
          ),
          GoRoute(
            path: '/zones/new',
            builder: (context, state) => const ZoneFormScreen(),
          ),
          GoRoute(
            path: '/zones/:zoneId',
            builder: (context, state) {
              final zoneId = state.pathParameters['zoneId'] ?? '';
              return ZoneFormScreen(zoneId: zoneId);
            },
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/reports/:reportType',
            builder: (context, state) {
              final reportType = state.pathParameters['reportType'] ?? '';
              return ReportDetailScreen(reportType: reportType);
            },
          ),
          GoRoute(
            path: '/support',
            builder: (context, state) => const TicketListScreen(),
          ),
          GoRoute(
            path: '/support/:ticketId',
            builder: (context, state) {
              final ticketId = state.pathParameters['ticketId'] ?? '';
              return TicketDetailScreen(ticketId: ticketId);
            },
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const PlatformSettingsScreen(),
          ),
          GoRoute(
            path: '/audit-log',
            builder: (context, state) => const AuditLogScreen(),
          ),
        ],
      ),
    ],
  );
});

class GrabAdminApp extends ConsumerWidget {
  const GrabAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Grab Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _adminPrimary,
          primary: _adminPrimary,
          secondary: _adminSecondary,
          tertiary: _adminAccent,
          brightness: Brightness.light,
          surface: const Color(0xFFF5F6FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: _adminPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: _adminSecondary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _adminAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _adminAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        dataTableTheme: DataTableThemeData(
          headingRowColor: WidgetStateProperty.all(
            const Color(0xFF1A1A2E).withOpacity(0.05),
          ),
          headingTextStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            color: _adminPrimary,
          ),
        ),
      ),
      routerConfig: router,
    );
  }
}
