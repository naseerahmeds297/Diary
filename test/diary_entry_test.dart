import 'package:daily_diary/features/diary/domain/diary_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime(2026, 12, 6, 21, 30);

  DiaryEntry make({String title = '', String body = ''}) => DiaryEntry(
        id: '1',
        title: title,
        body: body,
        createdAt: created,
        updatedAt: created,
        mood: 3,
        tags: const ['family', 'study'],
        photoPaths: const ['/tmp/a.jpg'],
        isFavorite: true,
      );

  group('DiaryEntry', () {
    test('survives a round trip through a map', () {
      final entry = make(title: 'Good day', body: 'Went well.');
      final copy = DiaryEntry.fromMap(entry.toMap());
      expect(copy.id, entry.id);
      expect(copy.title, 'Good day');
      expect(copy.body, 'Went well.');
      expect(copy.createdAt, created);
      expect(copy.mood, 3);
      expect(copy.tags, ['family', 'study']);
      expect(copy.photoPaths, ['/tmp/a.jpg']);
      expect(copy.isFavorite, isTrue);
    });

    test('displayTitle prefers title, then first line, then a fallback', () {
      expect(make(title: 'Hello', body: 'x').displayTitle, 'Hello');
      expect(make(body: 'First line\nSecond').displayTitle, 'First line');
      expect(make().displayTitle, 'Photo entry');
    });

    test('previewText skips the first line when it is used as the title', () {
      expect(make(body: 'First line\nSecond').previewText, 'Second');
      expect(make(title: 'T', body: 'Body').previewText, 'Body');
    });

    test('wordCount counts words', () {
      expect(make(body: '  one two\nthree ').wordCount, 3);
      expect(make().wordCount, 0);
    });

    test('withFavorite changes only the favorite flag', () {
      final entry = make(body: 'x').withFavorite(false);
      expect(entry.isFavorite, isFalse);
      expect(entry.body, 'x');
    });
  });
}
