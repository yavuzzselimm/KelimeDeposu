import 'package:hive/hive.dart';
import '../models/word_entry.dart';

class WordBox {
  static const String _boxName = 'word_entries';
  static late Box _box;

  static Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  static Box get box => _box;

  static List<WordEntry> getAll() {
    final list = _box.values
        .whereType<Map>()
        .map((m) => WordEntry.fromMap(m))
        .toList();

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // ✅ Bugün eklenenler
  static List<WordEntry> getToday() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    return getAll()
        .where((w) =>
    w.createdAt.isAfter(startOfDay) ||
        w.createdAt.isAtSameMomentAs(startOfDay))
        .toList();
  }

  // ✅ Bu hafta eklenenler (Pazartesi başlangıç)
  static List<WordEntry> getThisWeek({int weekStartsOn = DateTime.monday}) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    final diff = (startOfToday.weekday - weekStartsOn) % 7;
    final startOfWeek = startOfToday.subtract(Duration(days: diff));

    return getAll()
        .where((w) =>
    w.createdAt.isAfter(startOfWeek) ||
        w.createdAt.isAtSameMomentAs(startOfWeek))
        .toList();
  }

  static Future<void> add(WordEntry entry) async {
    await _box.put(entry.id, entry.toMap());
  }

  static Future<void> incrementCorrectCount(String id) async {
    final entry = WordEntry.fromMap(_box.get(id));
    final updated = WordEntry(
      id: entry.id,
      english: entry.english,
      turkish: entry.turkish,
      tags: entry.tags,
      examples: entry.examples,
      notes: entry.notes,
      correctAnswerCount: entry.correctAnswerCount + 1,
      createdAt: entry.createdAt,
    );
    await _box.put(id, updated.toMap());
  }

  static Future<void> remove(String id) async {
    await _box.delete(id);
  }
}