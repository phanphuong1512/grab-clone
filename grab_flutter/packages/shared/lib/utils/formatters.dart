import 'package:intl/intl.dart';

/// Utility formatters for currency, dates, and distances
class Formatters {
  Formatters._();

  static final _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  static final _compactCurrencyFormat = NumberFormat.compactCurrency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  /// Format amount in VND
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format amount in compact VND (e.g., 100K, 1.5M)
  static String currencyCompact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M ₫';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K ₫';
    }
    return _currencyFormat.format(amount);
  }

  /// Format date as "Jan 1, 2026"
  static String date(DateTime dateTime) {
    return DateFormat('MMM d, y').format(dateTime);
  }

  /// Format date as "Jan 1, 2026 14:30"
  static String dateTime(DateTime dateTime) {
    return DateFormat('MMM d, y HH:mm').format(dateTime);
  }

  /// Format date as relative time (e.g., "2 hours ago")
  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years year${years > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} min${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Format distance in km or m
  static String distance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    return '${meters.round()} m';
  }

  /// Format distance in km (input already in km)
  static String distanceKm(double km) {
    return '${km.toStringAsFixed(1)} km';
  }

  /// Format duration in minutes as readable string
  static String duration(int minutes) {
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '$hours hr${hours > 1 ? 's' : ''}';
      }
      return '$hours hr $remainingMinutes min';
    }
    return '$minutes min';
  }

  /// Format phone number for display (e.g., 0912 345 678)
  static String phone(String phoneNumber) {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10 && digits.startsWith('0')) {
      return '${digits.substring(0, 4)} ${digits.substring(4, 7)} ${digits.substring(7)}';
    }
    return phoneNumber;
  }
}
