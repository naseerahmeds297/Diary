import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../data/hive_diary_repository.dart';
import '../data/photo_storage.dart';
import '../domain/diary_entry.dart';
import '../domain/diary_repository.dart';

final diaryRepositoryProvider = Provider<DiaryRepository>(
  (ref) => HiveDiaryRepository(Hive.box<String>(entriesBoxName)),
);

class EntriesNotifier extends Notifier<List<DiaryEntry>> {
  DiaryRepository get _repo => ref.read(diaryRepositoryProvider);

  @override
  List<DiaryEntry> build() => _repo.getAll();

  Future<void> save(DiaryEntry entry) async {
    await _repo.save(entry);
    state = _repo.getAll();
  }

  Future<void> delete(String id) async {
    final matches = state.where((e) => e.id == id).toList();
    await _repo.delete(id);
    for (final entry in matches) {
      for (final path in entry.photoPaths) {
        await PhotoStorage.delete(path);
      }
    }
    state = _repo.getAll();
  }

  Future<void> toggleFavorite(String id) async {
    for (final entry in state) {
      if (entry.id == id) {
        await save(entry.withFavorite(!entry.isFavorite));
        return;
      }
    }
  }
}

final entriesProvider =
    NotifierProvider<EntriesNotifier, List<DiaryEntry>>(EntriesNotifier.new);

/// Every tag in use, most used first.
final allTagsProvider = Provider<List<String>>((ref) {
  final counts = <String, int>{};
  for (final entry in ref.watch(entriesProvider)) {
    for (final tag in entry.tags) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  final tags = counts.keys.toList()
    ..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
  return tags;
});
