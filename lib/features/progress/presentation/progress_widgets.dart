import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/current_user_id_provider.dart';
import '../../journal/providers/journal_providers.dart';
import '../../profile/providers/user_providers.dart';
import '../domain/streak_calculator.dart';
import '../domain/weekly_progress.dart';
import '../providers/progress_providers.dart';

class StreakCard extends ConsumerWidget {
  const StreakCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(streakProvider);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: streakAsync.when(
          skipLoadingOnReload: true,
          loading: () => const Text('Loading streak...'),
          error: (_, _) => _RetryRow(
            message: 'Could not load streak',
            onRetry: () => ref.invalidate(journalEntriesProvider),
          ),
          data: (StreakResult s) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_fire_department, color: Colors.orange),
                  const SizedBox(width: 12),
                  Text('${s.current} day streak', style: textTheme.titleLarge),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${s.freezesLeftThisMonth} of $kFreezesPerMonth freezes left this month',
                style: textTheme.bodyMedium,
              ),
              if (!s.loggedToday && s.current > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Log today to keep your streak going.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class WeeklyGoalsSection extends ConsumerWidget {
  const WeeklyGoalsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(weeklyProgressProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('This week', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        progressAsync.when(
          skipLoadingOnReload: true,
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (_, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _RetryRow(
                message: 'Could not load weekly goals.',
                onRetry: () {
                  ref.invalidate(journalEntriesProvider);
                  ref.invalidate(currentUserProvider);
                  ref.invalidate(focusTargetsProvider);
                },
              ),
            ),
          ),
          data: (items) => items.isEmpty
              ? const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Add focus areas to start tracking goals.'),
                  ),
                )
              : Card(
                  child: Column(
                    children: [for (final p in items) _GoalTile(progress: p)],
                  ),
                ),
        ),
      ],
    );
  }
}

class _GoalTile extends ConsumerWidget {
  const _GoalTile({required this.progress});

  final FocusAreaProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = progress.weeklyTarget;
    return ListTile(
      title: Text(progress.focusArea),
      subtitle: target == null
          ? Text('${progress.daysDone} days this week · tap to set a goal')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: (progress.daysDone / target).clamp(0.0, 1.0),
                ),
                const SizedBox(height: 4),
                Text('${progress.daysDone} of $target days'),
              ],
            ),
      trailing: progress.goalMet
          ? const Icon(Icons.check_circle, color: Colors.green)
          : null,
      onTap: () => _editGoal(context, ref),
    );
  }

  Future<void> _editGoal(BuildContext context, WidgetRef ref) async {
    // 0 means "no goal".
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${progress.focusArea}: days per week',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var n = 1; n <= 7; n++)
                    ChoiceChip(
                      label: Text('$n'),
                      selected: progress.weeklyTarget == n,
                      onSelected: (_) => Navigator.pop(context, n),
                    ),
                  if (progress.hasGoal)
                    ActionChip(
                      label: const Text('No goal'),
                      onPressed: () => Navigator.pop(context, 0),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == progress.weeklyTarget) return;

    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(focusGoalRepositoryProvider);
    try {
      if (picked == 0) {
        await repo.clearTarget(userId: userId, focusArea: progress.focusArea);
      } else {
        await repo.setTarget(
          userId: userId,
          focusArea: progress.focusArea,
          weeklyTarget: picked,
        );
      }
      ref.invalidate(focusTargetsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save goal: $e')));
      }
    }
  }
}

class _RetryRow extends StatelessWidget {
  const _RetryRow({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(message)),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
