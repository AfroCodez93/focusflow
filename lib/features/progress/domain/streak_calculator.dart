/// Streak rules:
/// - A day counts when it has at least one journal entry (in local time).
/// - Today without an entry is still "open": it neither counts nor breaks.
/// - A missed day is covered by a freeze if the calendar month of that day
///   still has freezes left ([freezesPerMonth]); freezes are applied
///   automatically. Frozen days keep the streak alive but do not add to it.
/// - Freezes only count as used when they actually bridge to an earlier
///   entry day, so a gap that ends the streak does not burn freezes.
class StreakResult {
  const StreakResult({
    required this.current,
    required this.frozenDays,
    required this.freezesLeftThisMonth,
    required this.loggedToday,
  });

  final int current;
  final List<DateTime> frozenDays;
  final int freezesLeftThisMonth;
  final bool loggedToday;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

StreakResult calculateStreak({
  required Iterable<DateTime> entryDates,
  required DateTime today,
  required int freezesPerMonth,
}) {
  final days = entryDates.map(dateOnly).toSet();
  final todayDate = dateOnly(today);
  final loggedToday = days.contains(todayDate);

  final committed = <DateTime>[];
  final pending = <DateTime>[];
  var count = 0;

  if (days.isNotEmpty) {
    final earliest = days.reduce((a, b) => a.isBefore(b) ? a : b);
    var cursor = loggedToday
        ? todayDate
        : DateTime(todayDate.year, todayDate.month, todayDate.day - 1);

    while (!cursor.isBefore(earliest)) {
      if (days.contains(cursor)) {
        count++;
        committed.addAll(pending);
        pending.clear();
      } else {
        final usedInMonth = [...committed, ...pending]
            .where((d) => d.year == cursor.year && d.month == cursor.month)
            .length;
        if (usedInMonth >= freezesPerMonth) break;
        pending.add(cursor);
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
  }

  final usedThisMonth = committed
      .where((d) => d.year == todayDate.year && d.month == todayDate.month)
      .length;

  return StreakResult(
    current: count,
    frozenDays: committed,
    freezesLeftThisMonth: freezesPerMonth - usedThisMonth,
    loggedToday: loggedToday,
  );
}
