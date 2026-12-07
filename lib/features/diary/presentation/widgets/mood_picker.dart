import 'package:flutter/material.dart';

import '../../domain/mood.dart';

class MoodPicker extends StatelessWidget {
  const MoodPicker({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(Mood.emojis.length, (i) {
        final selected = value == i;
        return Semantics(
          label: Mood.labels[i],
          button: true,
          selected: selected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(selected ? null : i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? scheme.primaryContainer : Colors.transparent,
              ),
              child: AnimatedScale(
                scale: selected ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  Mood.emojis[i],
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
