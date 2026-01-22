// lib/services/coptic_calendar_service.dart

class CopticCalendarService {
  // Check if today is 1 Tout (September 11)
  static bool is1Tout() {
    final now = DateTime.now();
    return now.month == 9 && now.day == 11;
  }
  
  // Get current Coptic year
  static int getCurrentCopticYear() {
    final now = DateTime.now();
    // If after September 11 (or on Sep 11), use current Gregorian year - 283
    // If before September 11, use previous year - 283
    if (now.month > 9 || (now.month == 9 && now.day >= 11)) {
      return now.year - 283;
    } else {
      return now.year - 284;
    }
  }
  
  // Check if we need to generate new keys (new Coptic year)
  static bool isNewCopticYear() {
    return is1Tout();
  }
  
  // Get all 1 Tout dates for next 50 years (for info display)
  static List<DateTime> getNext50Years1ToutDates() {
    final dates = <DateTime>[];
    final currentYear = DateTime.now().year;
    
    for (int year = currentYear; year <= currentYear + 50; year++) {
      dates.add(DateTime(year, 9, 11));
    }
    
    return dates;
  }
}