import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/supabase_client_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveDestination());
  }

  Future<void> _resolveDestination() async {
    if (!mounted) return;
    final client = ref.read(supabaseClientProvider);
    final session = client.auth.currentSession;

    if (session == null) {
      if (mounted) context.go('/login');
      return;
    }

    try {
      final userRow = await client
          .from('users')
          .select('has_completed_onboarding')
          .eq('id', session.user.id)
          .maybeSingle();

      final hasCompletedOnboarding =
          userRow?['has_completed_onboarding'] as bool? ?? false;

      if (!mounted) return;
      context.go(hasCompletedOnboarding ? '/home' : '/onboarding');
    } catch (e, st) {
      debugPrint('SplashScreen resolve failed: $e\n$st');
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
