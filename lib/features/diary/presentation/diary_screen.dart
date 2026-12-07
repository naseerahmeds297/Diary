import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/empty_state.dart';
import '../domain/diary_entry.dart';
import 'diary_providers.dart';
import 'entry_editor_screen.dart';
import 'widgets/entry_card.dart';

class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  void _openEditor(BuildContext context, [DiaryEntry? entry]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EntryEditorScreen(entry: entry),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(entriesProvider);
    final sorted = [...entries]..sort((a, b) {
        if (a.isFavorite != b.isFavorite) {
          return a.isFavorite ? -1 : 1;
        }
        return b.createdAt.compareTo(a.createdAt);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Diary')),
      body: sorted.isEmpty
          ? const EmptyState(
              icon: Icons.book_outlined,
              title: 'No entries yet',
              message: 'Tap "New entry" to write your first page.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: sorted.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final entry = sorted[i];
                return EntryCard(
                  entry: entry,
                  onTap: () => _openEditor(context, entry),
                  onToggleFavorite: () => ref
                      .read(entriesProvider.notifier)
                      .toggleFavorite(entry.id),
                )
                    .animate(
                      key: ValueKey<String>(entry.id),
                      delay: (30 * math.min(i, 8)).ms,
                    )
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.06, end: 0);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('New entry'),
      ),
    );
  }
}
