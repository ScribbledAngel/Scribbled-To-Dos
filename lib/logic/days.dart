/// The day rolls over at 4am, so a late dinner still belongs to today.
String dayKey(DateTime now) {
  final d = now.subtract(const Duration(hours: 4));
  return '${d.year}-${d.month}-${d.day}';
}

DateTime next4am(DateTime now) => now.hour < 4
    ? DateTime(now.year, now.month, now.day, 4)
    : DateTime(now.year, now.month, now.day + 1, 4);

/// Monday 00:00. Built from the calendar, so daylight saving can't shift it.
DateTime weekStart(DateTime now) =>
    DateTime(now.year, now.month, now.day - (now.weekday - DateTime.monday));

DateTime nextWeek(DateTime now) {
  final w = weekStart(now);
  return DateTime(w.year, w.month, w.day + 7);
}

double daysBetween(DateTime from, DateTime to) =>
    to.difference(from).inMinutes / (24 * 60);

/// Whole calendar days until TikTokmas starts. 0 during December.
int daysToTikTokmas(DateTime now) {
  if (now.month == 12) return 0;
  return DateTime.utc(
    now.year,
    12,
    1,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}
