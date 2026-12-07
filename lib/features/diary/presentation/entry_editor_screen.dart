import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/date_format.dart';
import '../data/photo_storage.dart';
import '../domain/diary_entry.dart';
import 'diary_providers.dart';
import 'widgets/mood_picker.dart';
import 'widgets/photo_strip.dart';
import 'widgets/tag_editor.dart';

class EntryEditorScreen extends ConsumerStatefulWidget {
  const EntryEditorScreen({super.key, this.entry});

  /// The entry being edited, or null when writing a new one.
  final DiaryEntry? entry;

  @override
  ConsumerState<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends ConsumerState<EntryEditorScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late final String _initialTitle;
  late final String _initialBody;
  late final List<String> _initialPhotos;
  final List<String> _addedPhotos = [];

  int? _mood;
  late List<String> _tags;
  late List<String> _photos;
  late bool _favorite;
  late DateTime _date;

  bool _textDirty = false;
  bool _otherDirty = false;
  bool _saving = false;

  bool get _isEditing => widget.entry != null;
  bool get _dirty => _textDirty || _otherDirty;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _initialTitle = entry?.title ?? '';
    _initialBody = entry?.body ?? '';
    _titleCtrl = TextEditingController(text: _initialTitle);
    _bodyCtrl = TextEditingController(text: _initialBody);
    _initialPhotos = List<String>.of(entry?.photoPaths ?? const []);
    _photos = List<String>.of(_initialPhotos);
    _tags = List<String>.of(entry?.tags ?? const []);
    _mood = entry?.mood;
    _favorite = entry?.isFavorite ?? false;
    _date = entry?.createdAt ?? DateTime.now();
    _titleCtrl.addListener(_onTextChanged);
    _bodyCtrl.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final changed =
        _titleCtrl.text != _initialTitle || _bodyCtrl.text != _initialBody;
    if (changed != _textDirty) {
      setState(() => _textDirty = changed);
    }
  }

  void _touch(VoidCallback change) {
    setState(() {
      change();
      _otherDirty = true;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    _touch(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
      );
    });
  }

  Future<void> _showPhotoSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source != null) {
      await _addPhoto(source);
    }
  }

  Future<void> _addPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = <XFile>[];
      if (source == ImageSource.gallery) {
        picked.addAll(await picker.pickMultiImage(imageQuality: 85));
      } else {
        final file = await picker.pickImage(source: source, imageQuality: 85);
        if (file != null) {
          picked.add(file);
        }
      }
      final saved = <String>[];
      for (final file in picked) {
        saved.add(await PhotoStorage.save(file));
      }
      if (!mounted || saved.isEmpty) {
        return;
      }
      _addedPhotos.addAll(saved);
      _touch(() => _photos.addAll(saved));
    } catch (_) {
      if (mounted) {
        _showMessage('Could not add the photo. Please try again.');
      }
    }
  }

  Future<void> _removePhoto(String path) async {
    _touch(() => _photos.remove(path));
    if (_addedPhotos.remove(path)) {
      await PhotoStorage.delete(path);
    }
  }

  Future<void> _deleteAddedPhotos() async {
    for (final path in _addedPhotos) {
      await PhotoStorage.delete(path);
    }
    _addedPhotos.clear();
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    if (title.isEmpty && body.isEmpty && _photos.isEmpty) {
      _showMessage('Write something or add a photo first.');
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final entry = DiaryEntry(
        id: widget.entry?.id ?? now.microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: _date,
        updatedAt: now,
        mood: _mood,
        tags: List<String>.of(_tags),
        photoPaths: List<String>.of(_photos),
        isFavorite: _favorite,
      );
      await ref.read(entriesProvider.notifier).save(entry);
      for (final path in _initialPhotos) {
        if (!_photos.contains(path)) {
          await PhotoStorage.delete(path);
        }
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage('Could not save the entry. Please try again.');
      }
    }
  }

  Future<void> _delete() async {
    final entry = widget.entry;
    if (entry == null) {
      return;
    }
    final confirmed = await _confirm(
      title: 'Delete this entry?',
      message: 'This cannot be undone.',
      cancelLabel: 'Cancel',
      confirmLabel: 'Delete',
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await _deleteAddedPhotos();
    await ref.read(entriesProvider.notifier).delete(entry.id);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _handleBack() async {
    final discard = await _confirm(
      title: 'Discard changes?',
      message: 'Your changes to this entry will be lost.',
      cancelLabel: 'Keep editing',
      confirmLabel: 'Discard',
    );
    if (discard != true) {
      return;
    }
    await _deleteAddedPhotos();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final suggestions = ref.watch(allTagsProvider);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit entry' : 'New entry'),
          actions: [
            IconButton(
              tooltip: _favorite ? 'Unpin' : 'Pin entry',
              onPressed: () => _touch(() => _favorite = !_favorite),
              icon: Icon(
                _favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: _favorite ? scheme.primary : null,
              ),
            ),
            if (_isEditing)
              IconButton(
                tooltip: 'Delete entry',
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline),
              ),
            IconButton(
              tooltip: 'Save',
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatDate(_date)} · ${formatTime(_date)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.headlineSmall,
              decoration: const InputDecoration.collapsed(
                hintText: 'Title (optional)',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bodyCtrl,
              minLines: 8,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.bodyLarge,
              decoration: const InputDecoration.collapsed(
                hintText: 'What happened today?',
              ),
            ),
            const _SectionLabel('How was your day?'),
            MoodPicker(
              value: _mood,
              onChanged: (value) => _touch(() => _mood = value),
            ),
            const _SectionLabel('Tags'),
            TagEditor(
              tags: _tags,
              suggestions: suggestions,
              onChanged: (tags) => _touch(() => _tags = tags),
            ),
            const _SectionLabel('Photos'),
            PhotoStrip(
              paths: _photos,
              onAdd: _showPhotoSheet,
              onRemove: _removePhoto,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check),
                label: const Text('Save entry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
