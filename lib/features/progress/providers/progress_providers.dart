import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/current_user_id_provider.dart';
import '../../../core/time/today_provider.dart';
import '../../../core/supabase/supabase_client_provider.dart';
import '../../journal/providers/journal_providers.dart';
import '../../profile/providers/user_providers.dart';
import '../data/focus_goal_repository.dart';
import '../domain/streak_calculator.dart';
import '../domain/weekly_progress.dart';

/// Streak freezes available per calendar month.
const kFreezesPerMonth = 2;

final focusGoalRepositoryProvider = Provider<FocusGoalRepository>((ref) {
  return FocusGoalRepository(ref.watch(supabaseClientProvider));
});

final focusTargetsProvider = FutureProvider<Map<String, int>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Future.value(const <String, int>{});
  return ref.watch(focusGoalRepositoryProvider).fetchTargets(userId);
});

final streakProvider = FutureProvider<StreakResult>((ref) async {
  final today = ref.watch(todayProvider);
  final entries = await ref.watch(journalEntriesProvider.future);
  return calculateStreak(
    entryDates: entries.map((e) => e.createdAt.toLocal()),
    today: today,
    freezesPerMonth: kFreezesPerMonth,
  );
});

final weeklyProgressProvider = FutureProvider<List<FocusAreaProgress>>((
  ref,
) async {
  final today = ref.watch(todayProvider);
  final entries = await ref.watch(journalEntriesProvider.future);
  final user = await ref.watch(currentUserProvider.future);
  // Goals failing to load (offline, migration not run) should not hide the
  // day counts, which come from entries.
  Map<String, int> targets;
  try {
    targets = await ref.watch(focusTargetsProvider.future);
  } catch (_) {
    targets = const {};
  }
  return calculateWeeklyProgress(
    focusAreas: user?.focusAreaList ?? const [],
    entries: entries.map(
      (e) => (date: e.createdAt.toLocal(), focusArea: e.focusArea),
    ),
    weeklyTargets: targets,
    today: today,
  );
});
