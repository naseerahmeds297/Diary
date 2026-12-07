import 'diary_entry.dart';

abstract class DiaryRepository {
  /// All entries, newest first.
  List<DiaryEntry> getAll();

  Future<void> save(DiaryEntry entry);

  Future<void> delete(String id);
}
