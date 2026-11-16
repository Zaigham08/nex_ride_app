import 'package:intl/intl.dart';

class Formatters {
  static String formatFare(num amount, {String currency = 'PKR'}) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return '$currency ${formatter.format(amount.round())}';
  }

  static String formatDistance(num distanceMeters) {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = distanceMeters / 1000;
    return '${km.toStringAsFixed(1)} km';
  }

  static String formatDuration(num durationSeconds) {
    final minutes = (durationSeconds / 60).round();
    if (minutes < 60) {
      return '$minutes mins';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '$hours hr${hours > 1 ? "s" : ""}';
    }
    return '$hours hr $remainingMinutes mins';
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }
}
