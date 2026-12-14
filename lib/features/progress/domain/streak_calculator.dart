/// Streak rules:
/// - A day counts when it has at least one journal entry (in local time).
/// - Today without an entry is still "open": it neither counts nor breaks.
/// - A missed day is covered by a freeze if the calendar month of that day
///   still has freezes left ([freezesPerMonth]); freezes are applied
///   automatically. Frozen days keep the streak alive but do not add to it.
/// - A gap is frozen only if it can be covered entirely; a gap too long to
///   cover resets the streak and uses no freezes. Freezes used by earlier,
///   since-broken streaks still count toward that month's limit.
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
  final todayDate = dateOnly(today);
  // Entries dated after today (clock skew) are ignored.
  final days =
      entryDates
          .map(dateOnly)
          .where((d) => !d.isAfter(todayDate))
          .toSet()
          .toList()
        ..sort();
  final loggedToday = days.isNotEmpty && days.last == todayDate;

  // Freezes used per calendar month across the whole history.
  final used = <(int, int), int>{};
  var streak = 0;
  var frozen = <DateTime>[];

  // Missed days strictly between [from] and [to].
  List<DateTime> gapBetween(DateTime from, DateTime to) => [
    for (
      var d = DateTime(from.year, from.month, from.day + 1);
      d.isBefore(to);
      d = DateTime(d.year, d.month, d.day + 1)
    )
      d,
  ];

  // Uses freezes for the whole gap if every month involved has enough left.
  bool tryFreeze(List<DateTime> gap) {
    final need = <(int, int), int>{};
    for (final d in gap) {
      need.update((d.year, d.month), (n) => n + 1, ifAbsent: () => 1);
    }
    final fits = need.entries.every(
      (e) => (used[e.key] ?? 0) + e.value <= freezesPerMonth,
    );
    if (!fits) return false;
    need.forEach((k, n) => used[k] = (used[k] ?? 0) + n);
    return true;
  }

  DateTime? prev;
  for (final day in days) {
    if (prev == null) {
      streak = 1;
    } else {
      final gap = gapBetween(prev, day);
      if (gap.isEmpty || tryFreeze(gap)) {
        streak++;
        frozen.addAll(gap);
      } else {
        streak = 1;
        frozen = [];
      }
    }
    prev = day;
  }

  // Open end: days missed between the last entry and today. Today itself
  // is still open, so only up to yesterday needs covering.
  if (prev != null && !loggedToday) {
    final gap = gapBetween(prev, todayDate);
    if (gap.isEmpty || tryFreeze(gap)) {
      frozen.addAll(gap);
    } else {
      streak = 0;
      frozen = [];
    }
  }

  final usedThisMonth = used[(todayDate.year, todayDate.month)] ?? 0;
  return StreakResult(
    current: streak,
    frozenDays: frozen,
    freezesLeftThisMonth: freezesPerMonth - usedThisMonth,
    loggedToday: loggedToday,
  );
}
