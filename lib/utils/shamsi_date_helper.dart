import 'package:shamsi_date/shamsi_date.dart';

class ShamsiDateHelper {
  static String formatJalaliDate(Jalali date) =>
      '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';

  static String formatGregorian(Jalali jalali) {
    final g = jalali.toGregorian();
    return '${g.year}/${g.month.toString().padLeft(2, '0')}/${g.day.toString().padLeft(2, '0')}';
  }

  static bool isWeekendOrHoliday(Jalali jalali) {
    // Shamsi week: day 6 = Jomeh (Friday), day 7 = Shanbeh (Saturday)
    // Saturday to Wednesday are normal work days
    // Thursday = weekday 5, Friday = weekday 6 in Shamsi week numbering
    return jalali.weekday == DateTime.thursday || jalali.weekday == DateTime.friday;
  }
}
