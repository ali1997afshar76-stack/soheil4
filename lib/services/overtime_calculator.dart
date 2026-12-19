import 'package:overtime_manager/models/overtime_record.dart';

class OvertimeCalculator {
  static const int normalEndHour = 16;
  static const int normalEndMinute = 30;

  static double calculate({
    required String startTime,
    required String endTime,
    required bool isWeekendOrHoliday,
  }) {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);

    if (start == null || end == null) return 0.0;

    // Handle overnight shifts
    int endMinutes = end.inMinutesSinceMidnight;
    int startMinutes = start.inMinutesSinceMidnight;
    if (endMinutes < startMinutes) {
      endMinutes += 24 * 60;
    }

    double totalWorked = (endMinutes - startMinutes) / 60.0;
    if (totalWorked < 0) return 0.0;

    if (isWeekendOrHoliday) {
      return _round(totalWorked);
    }

    // Normal day (Saturday to Wednesday)
    int normalEnd = normalEndHour * 60 + normalEndMinute;

    if (startMinutes >= normalEnd) {
      // Started after normal hours — entire duration is overtime
      return _round(totalWorked);
    }

    if (endMinutes <= normalEnd) {
      // Left before or at normal end — no overtime
      return 0.0;
    }

    // Overtime = time after 16:30
    double overtimeHours = (endMinutes - normalEnd) / 60.0;
    return _round(overtimeHours);
  }

  static double _round(double value) => double.parse(value.toStringAsFixed(2));

  static _TimeOnly? _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return _TimeOnly(h, m);
  }
}

class _TimeOnly {
  final int hour;
  final int minute;
  const _TimeOnly(this.hour, this.minute);

  int get inMinutesSinceMidnight => hour * 60 + minute;
}
