import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoStorage {
  const PhotoStorage._();

  static int _counter = 0;

  /// Copies a picked photo into the app's own folder and returns its path.
  static Future<String> save(XFile source) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}photos');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    var ext = '.jpg';
    final dot = source.path.lastIndexOf('.');
    if (dot != -1 && source.path.length - dot <= 5) {
      ext = source.path.substring(dot);
    }
    _counter++;
    final name = '${DateTime.now().microsecondsSinceEpoch}_$_counter$ext';
    final target = '${dir.path}${Platform.pathSeparator}$name';
    await File(source.path).copy(target);
    return target;
  }

  static Future<void> delete(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Nothing more to do if the file cannot be removed.
    }
  }
}
