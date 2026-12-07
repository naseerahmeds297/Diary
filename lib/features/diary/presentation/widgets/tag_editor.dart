import 'package:flutter/material.dart';

class TagEditor extends StatefulWidget {
  const TagEditor({
    super.key,
    required this.tags,
    required this.suggestions,
    required this.onChanged,
  });

  final List<String> tags;
  final List<String> suggestions;
  final ValueChanged<List<String>> onChanged;

  @override
  State<TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends State<TagEditor> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _normalise(String raw) {
    var tag = raw.trim().toLowerCase();
    while (tag.startsWith('#')) {
      tag = tag.substring(1);
    }
    tag = tag.replaceAll(RegExp(r'\s+'), '-');
    if (tag.length > 24) {
      tag = tag.substring(0, 24);
    }
    return tag;
  }

  void _add(String raw) {
    final tag = _normalise(raw);
    _controller.clear();
    if (tag.isEmpty || widget.tags.contains(tag)) {
      return;
    }
    widget.onChanged([...widget.tags, tag]);
  }

  void _remove(String tag) {
    widget.onChanged(widget.tags.where((t) => t != tag).toList());
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.suggestions
        .where((s) => !widget.tags.contains(s))
        .take(8)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.tags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in widget.tags)
                InputChip(
                  label: Text('#$tag'),
                  onDeleted: () => _remove(tag),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.done,
          onSubmitted: _add,
          decoration: InputDecoration(
            hintText: 'Add a tag',
            prefixIcon: const Icon(Icons.tag),
            suffixIcon: IconButton(
              tooltip: 'Add tag',
              icon: const Icon(Icons.add),
              onPressed: () => _add(_controller.text),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        if (available.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in available)
                ActionChip(
                  label: Text('#$tag'),
                  onPressed: () => _add(tag),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
