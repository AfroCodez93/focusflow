class AppUser {
  const AppUser({
    required this.id,
    required this.createdAt,
    this.name,
    this.role,
    this.reminderTime,
    this.streakCount = 0,
    this.hasCompletedOnboarding = false,
    this.notificationsEnabled = false,
    this.lastNotifDate,
    this.isPro = false,
    this.focusAreas,
    this.biggestChallenge,
  });

  final String id;
  final DateTime createdAt;
  final String? name;
  final String? role;
  final String? reminderTime;
  final int streakCount;
  final bool hasCompletedOnboarding;
  final bool notificationsEnabled;
  final DateTime? lastNotifDate;
  final bool isPro;
  final String? focusAreas;
  final String? biggestChallenge;

  /// Focus areas from onboarding, parsed from the comma-separated column.
  List<String> get focusAreaList => (focusAreas ?? '')
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      name: json['name'] as String?,
      role: json['role'] as String?,
      reminderTime: json['reminder_time'] as String?,
      streakCount: json['streak_count'] as int? ?? 0,
      hasCompletedOnboarding:
          json['has_completed_onboarding'] as bool? ?? false,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? false,
      lastNotifDate: json['last_notif_date'] == null
          ? null
          : DateTime.parse(json['last_notif_date'] as String),
      isPro: json['is_pro'] as bool? ?? false,
      focusAreas: json['focus_areas'] as String?,
      biggestChallenge: json['biggest_challenge'] as String?,
    );
  }
}
