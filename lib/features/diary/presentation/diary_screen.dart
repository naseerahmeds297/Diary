import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diary')),
      body: const EmptyState(
        icon: Icons.book_outlined,
        title: 'No entries yet',
        message: 'Your diary entries will appear here.',
      ),
    );
  }
}
