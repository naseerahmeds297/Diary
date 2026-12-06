import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: const EmptyState(
        icon: Icons.check_circle_outline,
        title: 'No habits yet',
        message: 'Your habits will appear here.',
      ),
    );
  }
}
