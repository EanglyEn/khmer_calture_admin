import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/error_box.dart';
import '../items/item_catalog.dart';
import 'records_repository.dart';

class RecordEditorDialog extends ConsumerStatefulWidget {
  const RecordEditorDialog({super.key, this.record});

  final CultureRecord? record;

  @override
  ConsumerState<RecordEditorDialog> createState() => _RecordEditorDialogState();
}

class _RecordEditorDialogState extends ConsumerState<RecordEditorDialog> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.record?.title);
  late final _description = TextEditingController(text: widget.record?.description);
  late final _province = TextEditingController(text: widget.record?.province);
  late final _tags = TextEditingController(text: widget.record?.tags.join(', '));
  late RecordCategory _category = widget.record?.category ?? RecordCategory.other;
  bool _saving = false;
  Object? _error;

  @override
  void dispose() {
    for (final c in [_title, _description, _province, _tags]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final record = CultureRecord(
      title: _title.text.trim(),
      category: _category,
      description: _description.text.trim(),
      province: _province.text.trim(),
      tags: [for (final t in _tags.text.split(',')) if (t.trim().isNotEmpty) t.trim()],
    );
    try {
      final repo = ref.read(recordsRepositoryProvider);
      final id = widget.record?.id;
      if (id == null) {
        await repo.create(record);
      } else {
        await repo.update(id, record);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration label(String text, {String? helper}) =>
        InputDecoration(labelText: text, helperText: helper, border: const OutlineInputBorder());
    return AlertDialog(
      title: Text(widget.record == null ? 'New record' : 'Edit record ${widget.record!.id}'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_error != null) ...[ErrorBox(error: _error!), const SizedBox(height: 16)],
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: label('Title'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RecordCategory>(
                initialValue: _category,
                decoration: label('Category'),
                items: [for (final c in RecordCategory.values) DropdownMenuItem(value: c, child: Text(c.name))],
                onChanged: (c) => setState(() => _category = c ?? _category),
              ),
              const SizedBox(height: 16),
              TextFormField(controller: _description, minLines: 3, maxLines: 8, decoration: label('Description')),
              const SizedBox(height: 16),
              TextFormField(controller: _province, decoration: label('Province')),
              const SizedBox(height: 16),
              TextFormField(controller: _tags, decoration: label('Tags', helper: 'Separate with commas')),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }
}
