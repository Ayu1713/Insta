import 'package:intl/intl.dart';

class IgFormat {
  /// Full number with commas — Instagram Summary cards (e.g. 2,532).
  static String plainNumber(num value) =>
      NumberFormat('#,###').format(value.round());

  static String compactNumber(num value) {
    if (value >= 1000000) {
      final v = value / 1000000;
      return v == v.roundToDouble()
          ? '${v.toInt()}M'
          : '${v.toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      final v = value / 1000;
      if (v >= 100) return '${v.round()}K';
      if (v == v.roundToDouble()) return '${v.toInt()}K';
      final s = v.toStringAsFixed(1);
      return s.endsWith('.0') ? '${v.toInt()}K' : '${s}K';
    }
    return NumberFormat('#,###').format(value.round());
  }

  static String viewsLabel(num views) => '${compactNumber(views)} views';

  static String percent(num value, {int decimals = 1}) {
    if (value == value.roundToDouble() && decimals > 0) {
      // keep one decimal like Instagram (42.4%, 0.0%)
      return '${value.toStringAsFixed(decimals)}%';
    }
    return '${value.toStringAsFixed(decimals)}%';
  }

  static String seconds(num seconds) => '${seconds.round()}s';

  static String durationLabel(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String chartAxis(num value) {
    if (value >= 1000) return compactNumber(value);
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(0);
  }
}
