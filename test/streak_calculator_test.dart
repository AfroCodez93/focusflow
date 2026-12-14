import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/progress/domain/streak_calculator.dart';

DateTime d(int m, int day) => DateTime(2026, m, day);

StreakResult calc(List<DateTime> days, DateTime today, {int freezes = 2}) =>
    calculateStreak(entryDates: days, today: today, freezesPerMonth: freezes);

void main() {
  test('no entries -> zero streak, all freezes left', () {
    final r = calc([], d(12, 14));
    expect(r.current, 0);
    expect(r.freezesLeftThisMonth, 2);
    expect(r.loggedToday, isFalse);
  });

  test('consecutive days including today', () {
    final r = calc([d(12, 12), d(12, 13), d(12, 14)], d(12, 14));
    expect(r.current, 3);
    expect(r.loggedToday, isTrue);
    expect(r.frozenDays, isEmpty);
  });

  test('today not logged yet does not break the streak', () {
    final r = calc([d(12, 12), d(12, 13)], d(12, 14));
    expect(r.current, 2);
    expect(r.loggedToday, isFalse);
  });

  test('multiple entries on the same day count once', () {
    final r = calc([
      DateTime(2026, 12, 14, 8),
      DateTime(2026, 12, 14, 20),
      d(12, 13),
    ], d(12, 14));
    expect(r.current, 2);
  });

  test('one missed day is covered by a freeze', () {
    final r = calc([d(12, 10), d(12, 11), d(12, 13), d(12, 14)], d(12, 14));
    expect(r.current, 4);
    expect(r.frozenDays, [d(12, 12)]);
    expect(r.freezesLeftThisMonth, 1);
  });

  test('missing yesterday and today: yesterday is frozen', () {
    final r = calc([d(12, 11), d(12, 12)], d(12, 14));
    expect(r.current, 2);
    expect(r.frozenDays, [d(12, 13)]);
  });

  test(
    'gap larger than freezes left breaks streak without burning freezes',
    () {
      // 3-day gap (Dec 9-11) with 2 freezes: streak is just Dec 12-14.
      final r = calc([d(12, 8), d(12, 12), d(12, 13), d(12, 14)], d(12, 14));
      expect(r.current, 3);
      expect(r.frozenDays, isEmpty);
      expect(r.freezesLeftThisMonth, 2);
    },
  );

  test('freezes are limited per calendar month', () {
    // Gaps on Dec 3, Dec 6, Dec 9: the third exceeds 2 freezes in December.
    final days = [
      for (var i = 1; i <= 14; i++)
        if (i != 3 && i != 6 && i != 9) d(12, i),
    ];
    final r = calc(days, d(12, 14));
    // Dec 3 and Dec 6 used both December freezes, so the Dec 9 miss broke
    // the streak; it restarts on Dec 10.
    expect(r.current, 5);
    expect(r.frozenDays, isEmpty);
    expect(r.freezesLeftThisMonth, 0);
  });

  test('freezes used last month do not reduce this month', () {
    final r = calc([
      d(11, 27),
      d(11, 29),
      d(11, 30),
      d(12, 1),
      d(12, 2),
    ], d(12, 2));
    expect(r.current, 5);
    expect(r.frozenDays, [d(11, 28)]);
    expect(r.freezesLeftThisMonth, 2);
  });

  test('zero freezes per month means strict streak', () {
    final r = calc([d(12, 10), d(12, 12)], d(12, 12), freezes: 0);
    expect(r.current, 1);
  });

  test('freezes used by an earlier, broken streak still count this month', () {
    // Dec 2-3 frozen (Dec 1 -> 4), then Dec 5-7 gap breaks it (only 0 left).
    final r = calc([
      d(12, 1),
      d(12, 4),
      d(12, 8),
      d(12, 9),
      d(12, 10),
    ], d(12, 10));
    expect(r.current, 3);
    expect(r.freezesLeftThisMonth, 0);
    expect(r.frozenDays, isEmpty);

    // A further one-day gap can no longer be frozen in December.
    final r2 = calc([
      d(12, 1),
      d(12, 4),
      d(12, 8),
      d(12, 9),
      d(12, 10),
      d(12, 12),
    ], d(12, 12));
    expect(r2.current, 1);
  });

  test('gap across a month boundary uses each month\'s freezes', () {
    final r = calc([d(11, 28), d(12, 3)], d(12, 3));
    expect(r.current, 2);
    expect(r.frozenDays, [d(11, 29), d(11, 30), d(12, 1), d(12, 2)]);
    expect(r.freezesLeftThisMonth, 0);
  });

  test('streak continues across the year boundary', () {
    final r = calculateStreak(
      entryDates: [
        DateTime(2026, 12, 30),
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ],
      today: DateTime(2027, 1, 1),
      freezesPerMonth: 2,
    );
    expect(r.current, 3);
  });

  test('streak resets when the open gap before today is too long', () {
    final r = calc([d(12, 1), d(12, 2)], d(12, 6)); // Dec 3-5 missed
    expect(r.current, 0);
    expect(r.freezesLeftThisMonth, 2);
  });
}
