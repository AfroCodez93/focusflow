import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current local date. Updates at local midnight and when the app resumes,
/// so streaks and weekly progress roll over without a restart.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final listener = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(() {
      _timer?.cancel();
      listener.dispose();
    });
    _scheduleMidnight();
    return _now();
  }

  static DateTime _now() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  void _refresh() {
    final now = _now();
    if (now != state) state = now;
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _timer?.cancel();
    final n = DateTime.now();
    final next = DateTime(n.year, n.month, n.day + 1);
    _timer = Timer(next.difference(n) + const Duration(seconds: 1), _refresh);
  }
}
