import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/verification_status_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/menu/menu_management_screen.dart';
import 'features/menu/category_form_screen.dart';
import 'features/menu/menu_item_form_screen.dart';
import 'features/menu/variant_form_screen.dart';
import 'features/products/product_management_screen.dart';
import 'features/products/product_form_screen.dart';
import 'features/products/inventory_screen.dart';
import 'features/rooms/room_management_screen.dart';
import 'features/rooms/room_form_screen.dart';
import 'features/rooms/availability_calendar_screen.dart';
import 'features/rooms/booking_list_screen.dart';
import 'features/orders/order_list_screen.dart';
import 'features/orders/order_detail_screen.dart';
import 'features/orders/order_history_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/reports/popular_items_screen.dart';
import 'features/settings/store_settings_screen.dart';
import 'features/settings/notification_settings_screen.dart';

const _merchantPrimary = Color(0xFF00B14F);
const _merchantSecondary = Color(0xFF006838);

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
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
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/menu',
        builder: (context, state) => const MenuManagementScreen(),
      ),
      GoRoute(
        path: '/menu/category',
        builder: (context, state) => const CategoryFormScreen(),
      ),
      GoRoute(
        path: '/menu/category/:categoryId',
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId'] ?? '';
          return CategoryFormScreen(categoryId: categoryId);
        },
      ),
      GoRoute(
        path: '/menu/item',
        builder: (context, state) {
          final categoryId = state.uri.queryParameters['categoryId'] ?? '';
          return MenuItemFormScreen(categoryId: categoryId);
        },
      ),
      GoRoute(
        path: '/menu/item/:itemId',
        builder: (context, state) {
          final itemId = state.pathParameters['itemId'] ?? '';
          final categoryId = state.uri.queryParameters['categoryId'] ?? '';
          return MenuItemFormScreen(itemId: itemId, categoryId: categoryId);
        },
      ),
      GoRoute(
        path: '/menu/variant',
        builder: (context, state) {
          final itemId = state.uri.queryParameters['itemId'] ?? '';
          return VariantFormScreen(itemId: itemId);
        },
      ),
      GoRoute(
        path: '/menu/variant/:variantId',
        builder: (context, state) {
          final variantId = state.pathParameters['variantId'] ?? '';
          final itemId = state.uri.queryParameters['itemId'] ?? '';
          return VariantFormScreen(variantId: variantId, itemId: itemId);
        },
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductManagementScreen(),
      ),
      GoRoute(
        path: '/products/new',
        builder: (context, state) => const ProductFormScreen(),
      ),
      GoRoute(
        path: '/products/:productId',
        builder: (context, state) {
          final productId = state.pathParameters['productId'] ?? '';
          return ProductFormScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/rooms',
        builder: (context, state) => const RoomManagementScreen(),
      ),
      GoRoute(
        path: '/rooms/new',
        builder: (context, state) => const RoomFormScreen(),
      ),
      GoRoute(
        path: '/rooms/:roomId',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId'] ?? '';
          return RoomFormScreen(roomId: roomId);
        },
      ),
      GoRoute(
        path: '/rooms/availability',
        builder: (context, state) => const AvailabilityCalendarScreen(),
      ),
      GoRoute(
        path: '/rooms/bookings',
        builder: (context, state) => const BookingListScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderListScreen(),
      ),
      GoRoute(
        path: '/orders/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return OrderDetailScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/orders/history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/reports/popular-items',
        builder: (context, state) => const PopularItemsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const StoreSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/notifications',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
    ],
  );
});

class GrabMerchantApp extends ConsumerWidget {
  const GrabMerchantApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Grab Merchant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _merchantPrimary,
          primary: _merchantPrimary,
          secondary: _merchantSecondary,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _merchantPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _merchantPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 2,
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
      ),
      routerConfig: router,
    );
  }
}
