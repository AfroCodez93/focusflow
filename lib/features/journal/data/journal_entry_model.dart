class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.userId,
    required this.createdAt,
    this.highlight,
    this.body,
    this.focusArea,
  });

  final String id;
  final String userId;
  final DateTime createdAt;
  final String? highlight;
  final String? body;
  final String? focusArea;

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      highlight: json['highlight'] as String?,
      body: json['body'] as String?,
      focusArea: json['focus_area'] as String?,
    );
  }
}
