import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/theme/theme_provider.dart';
import 'features/diary/data/hive_diary_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  await Hive.openBox<dynamic>(settingsBoxName);
  await Hive.openBox<String>(entriesBoxName);
  runApp(const ProviderScope(child: DailyDiaryApp()));
}
