class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.title = '',
    this.mood,
    this.tags = const [],
    this.photoPaths = const [],
    this.isFavorite = false,
  });

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      mood: map['mood'] as int?,
      tags: List<String>.from((map['tags'] as List<dynamic>?) ?? const []),
      photoPaths:
          List<String>.from((map['photoPaths'] as List<dynamic>?) ?? const []),
      isFavorite: (map['isFavorite'] as bool?) ?? false,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 0 (awful) to 4 (great), or null when no mood was picked.
  final int? mood;
  final List<String> tags;
  final List<String> photoPaths;
  final bool isFavorite;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'mood': mood,
        'tags': tags,
        'photoPaths': photoPaths,
        'isFavorite': isFavorite,
      };

  DiaryEntry withFavorite(bool value) => DiaryEntry(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        updatedAt: updatedAt,
        mood: mood,
        tags: tags,
        photoPaths: photoPaths,
        isFavorite: value,
      );

  String get displayTitle {
    final t = title.trim();
    if (t.isNotEmpty) {
      return t;
    }
    final first = body.trim().split('\n').first.trim();
    if (first.isNotEmpty) {
      return first;
    }
    return photoPaths.isNotEmpty ? 'Photo entry' : 'Untitled';
  }

  String get previewText {
    final b = body.trim();
    if (title.trim().isNotEmpty) {
      return b;
    }
    final idx = b.indexOf('\n');
    return idx == -1 ? '' : b.substring(idx + 1).trim();
  }

  int get wordCount {
    final b = body.trim();
    return b.isEmpty ? 0 : b.split(RegExp(r'\s+')).length;
  }
}
