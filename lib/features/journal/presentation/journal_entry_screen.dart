import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/supabase_client_provider.dart';
import '../../profile/providers/user_providers.dart';
import '../providers/journal_providers.dart';

class JournalEntryScreen extends ConsumerStatefulWidget {
  const JournalEntryScreen({super.key});

  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _highlightController = TextEditingController();
  final _bodyController = TextEditingController();

  String? _selectedFocusArea;
  bool _isLoading = false;

  @override
  void dispose() {
    _highlightController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId == null) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(journalRepositoryProvider).createEntry(
            userId: userId,
            highlight: _highlightController.text.trim(),
            body: _bodyController.text.trim(),
            focusArea: _selectedFocusArea,
          );
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final focusAreas = userAsync.valueOrNull?.focusAreas
        ?.split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('New entry'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: _isLoading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _highlightController,
                  decoration: const InputDecoration(
                    labelText: "Today's highlight",
                    hintText: 'What is the one thing you want to accomplish?',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Add a highlight' : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Notes / reflection',
                    hintText: 'Optional — anything else on your mind?',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                ),
                if (focusAreas != null && focusAreas.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Focus area',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: focusAreas.map((area) {
                      final selected = _selectedFocusArea == area;
                      return FilterChip(
                        label: Text(area),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedFocusArea = selected ? null : area;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
