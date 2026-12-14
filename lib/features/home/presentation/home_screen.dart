import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';
import '../../journal/providers/journal_providers.dart';
import '../../progress/presentation/progress_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              const StreakCard(),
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
              const SizedBox(height: 24),
              const WeeklyGoalsSection(),
              const SizedBox(height: 80),
            ],
          ),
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
          highlight ??
              'No highlight pinned yet. Write a journal entry to pin one.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
