import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/progress/domain/weekly_progress.dart';

void main() {
  test('startOfWeek returns Monday', () {
    expect(startOfWeek(DateTime(2026, 12, 14)), DateTime(2026, 12, 14)); // Mon
    expect(startOfWeek(DateTime(2026, 12, 20, 23)), DateTime(2026, 12, 14));
    expect(startOfWeek(DateTime(2026, 12, 13)), DateTime(2026, 12, 7)); // Sun
  });

  test('counts distinct days per focus area in the current week only', () {
    final today = DateTime(2026, 12, 17); // Thursday
    final result = calculateWeeklyProgress(
      focusAreas: ['Fitness', 'Career', 'Reading'],
      entries: [
        (date: DateTime(2026, 12, 14, 7), focusArea: 'Fitness'),
        (date: DateTime(2026, 12, 14, 19), focusArea: 'Fitness'), // same day
        (date: DateTime(2026, 12, 16), focusArea: 'Fitness'),
        (date: DateTime(2026, 12, 13), focusArea: 'Fitness'), // last week
        (date: DateTime(2026, 12, 15), focusArea: 'Career'),
        (date: DateTime(2026, 12, 15), focusArea: null),
        (date: DateTime(2026, 12, 16), focusArea: 'Removed area'),
      ],
      weeklyTargets: {'Fitness': 2, 'Career': 3},
      today: today,
    );

    expect(result.map((p) => p.focusArea), ['Fitness', 'Career', 'Reading']);

    final fitness = result[0];
    expect(fitness.daysDone, 2);
    expect(fitness.weeklyTarget, 2);
    expect(fitness.goalMet, isTrue);

    final career = result[1];
    expect(career.daysDone, 1);
    expect(career.goalMet, isFalse);

    final reading = result[2];
    expect(reading.daysDone, 0);
    expect(reading.hasGoal, isFalse);
    expect(reading.goalMet, isFalse);
  });
}
