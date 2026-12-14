import 'streak_calculator.dart';

class FocusAreaProgress {
  const FocusAreaProgress({
    required this.focusArea,
    required this.daysDone,
    this.weeklyTarget,
  });

  final String focusArea;

  /// Distinct days this week with an entry tagged with [focusArea].
  final int daysDone;

  /// Days per week the user aims for; null when no goal is set.
  final int? weeklyTarget;

  bool get hasGoal => weeklyTarget != null;
  bool get goalMet => hasGoal && daysDone >= weeklyTarget!;
}

/// Monday of the week containing [day] (local date).
DateTime startOfWeek(DateTime day) {
  final d = dateOnly(day);
  return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

/// Progress for each of [focusAreas] in the Monday–Sunday week containing
/// [today]. [entries] are (local date, focus area) pairs.
List<FocusAreaProgress> calculateWeeklyProgress({
  required List<String> focusAreas,
  required Iterable<({DateTime date, String? focusArea})> entries,
  required Map<String, int> weeklyTargets,
  required DateTime today,
}) {
  final weekStart = startOfWeek(today);
  final weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);

  final daysByArea = <String, Set<DateTime>>{};
  for (final e in entries) {
    final area = e.focusArea;
    if (area == null) continue;
    final d = dateOnly(e.date);
    if (d.isBefore(weekStart) || !d.isBefore(weekEnd)) continue;
    daysByArea.putIfAbsent(area, () => <DateTime>{}).add(d);
  }

  return [
    for (final area in focusAreas)
      FocusAreaProgress(
        focusArea: area,
        daysDone: daysByArea[area]?.length ?? 0,
        weeklyTarget: weeklyTargets[area],
      ),
  ];
}
