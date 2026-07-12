import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';
import '../../journal/providers/journal_providers.dart';
import '../../profile/providers/user_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final highlightAsync = ref.watch(latestHighlightProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusFlow'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Journal history',
            onPressed: () => context.push('/journal'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await context.push<bool>('/journal/new');
          if (created == true) {
            ref.invalidate(latestHighlightProvider);
            ref.invalidate(journalEntriesProvider);
          }
        },
        icon: const Icon(Icons.edit_note),
        label: const Text('New entry'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              userAsync.when(
                data: (user) => _StreakBadge(streakCount: user?.streakCount ?? 0),
                loading: () => const _StreakBadge(streakCount: 0, isLoading: true),
                error: (_, _) => const _StreakBadge(streakCount: 0),
              ),
              const SizedBox(height: 20),
              Text(
                'Your highlight',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              highlightAsync.when(
                data: (highlight) => _HighlightCard(highlight: highlight),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (_, _) => const _HighlightCard(highlight: null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streakCount, this.isLoading = false});

  final int streakCount;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const Icon(Icons.local_fire_department, color: Colors.orange),
            const SizedBox(width: 12),
            Text(
              isLoading ? 'Loading streak...' : '$streakCount day streak',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.highlight});

  final String? highlight;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          highlight ?? 'No highlight pinned yet. Write a journal entry to pin one.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
