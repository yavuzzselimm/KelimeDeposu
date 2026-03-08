class WordEntry {
  final String id;
  final String english;
  final String turkish;
  final List<String> tags;
  final List<String> examples;
  final String notes;
  final int correctAnswerCount; // Progress tracking
  final DateTime createdAt;

  WordEntry({
    required this.id,
    required this.english,
    required this.turkish,
    this.tags = const [],
    this.examples = const [],
    this.notes = '',
    this.correctAnswerCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'english': english,
    'turkish': turkish,
    'tags': tags,
    'examples': examples,
    'notes': notes,
    'correctAnswerCount': correctAnswerCount,
    'createdAt': createdAt.toIso8601String(),
  };

  static WordEntry fromMap(Map<dynamic, dynamic> map) {
    return WordEntry(
      id: (map['id'] ?? '').toString(),
      english: (map['english'] ?? '').toString(),
      turkish: (map['turkish'] ?? '').toString(),
      tags: List<String>.from(map['tags'] ?? []),
      examples: List<String>.from(map['examples'] ?? []),
      notes: (map['notes'] ?? '').toString(),
      correctAnswerCount: map['correctAnswerCount'] ?? 0,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}