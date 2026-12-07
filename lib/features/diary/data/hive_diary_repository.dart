import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../domain/diary_entry.dart';
import '../domain/diary_repository.dart';

const String entriesBoxName = 'entries';

class HiveDiaryRepository implements DiaryRepository {
  HiveDiaryRepository(this._box);

  final Box<String> _box;

  @override
  List<DiaryEntry> getAll() {
    final list = <DiaryEntry>[];
    for (final raw in _box.values) {
      try {
        list.add(
          DiaryEntry.fromMap(jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip an unreadable entry instead of breaking the whole list.
      }
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> save(DiaryEntry entry) async {
    await _box.put(entry.id, jsonEncode(entry.toMap()));
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
