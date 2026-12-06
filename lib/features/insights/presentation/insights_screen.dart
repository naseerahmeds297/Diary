import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: const EmptyState(
        icon: Icons.insights_outlined,
        title: 'Nothing to show yet',
        message: 'Write entries and track habits to see insights.',
      ),
    );
  }
}
