import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/error_box.dart';
import 'item_catalog.dart';
import 'items_repository.dart';

class ItemEditorPage extends ConsumerStatefulWidget {
  const ItemEditorPage({super.key, this.item});

  final Item? item;

  @override
  ConsumerState<ItemEditorPage> createState() => _ItemEditorPageState();
}

class _ItemEditorPageState extends ConsumerState<ItemEditorPage> {
  static const _json = JsonEncoder.withIndent('  ');

  final _form = GlobalKey<FormState>();
  final _scroll = ScrollController();
  late final Item _original = Map<String, dynamic>.from(widget.item ?? const {});
  late final bool _isNew = widget.item == null;

  late final _id = TextEditingController(text: _text('id'));
  late final _title = TextEditingController(text: _text('title'));
  late final _khmerTitle = TextEditingController(text: _text('khmerTitle'));
  late final _shortDescription = TextEditingController(text: _text('shortDescription'));
  late final _description = TextEditingController(text: _text('description'));
  late final _historicalEra = TextEditingController(text: _text('historicalEra'));
  late final _significance = TextEditingController(text: _text('significance'));
  late final _imageUrl = TextEditingController(text: _text('imageUrl'));
  late final _tags = TextEditingController(text: _list('tags').join(', '));
  late final _funFacts = TextEditingController(text: _list('funFacts').join('\n'));
  late final _details = TextEditingController(text: _pretty(_original['details']));
  late final _khmer = TextEditingController(text: _pretty(_original['khmer']));
  late final _location = TextEditingController(text: _pretty(_original['location']));

  late ItemCategory? _category = ItemCategory.fromKey(_original['category'] as String?);
  late bool _featured = _original['isFeatured'] == true;
  bool _saving = false;
  Object? _error;

  late final List<TextEditingController> _controllers = [
    _id, _title, _khmerTitle, _shortDescription, _description, _historicalEra, _significance,
    _imageUrl, _tags, _funFacts, _details, _khmer, _location,
  ];

  @override
  void initState() {
    super.initState();
    _imageUrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scroll.dispose();
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(String key) => _original[key] is String ? _original[key] as String : '';

  List<String> _list(String key) => [for (final v in (_original[key] as List? ?? const [])) '$v'];

  static String _pretty(Object? value) => value == null ? '' : _json.convert(value);

  static Object? _decode(String text) => text.trim().isEmpty ? null : jsonDecode(text);

  static String? _jsonError(String? text, {bool required = false}) {
    if (text == null || text.trim().isEmpty) return required ? 'Required' : null;
    try {
      final value = jsonDecode(text);
      return value is Map ? null : 'Must be a JSON object { … }';
    } on FormatException catch (e) {
      return 'Not valid JSON: ${e.message}';
    }
  }

  static String? _required(String? text) => text == null || text.trim().isEmpty ? 'Required' : null;

  void _changeCategory(ItemCategory? category) {
    setState(() => _category = category);
    if (category == null) return;
    Object? current;
    try {
      current = _decode(_details.text);
    } on FormatException {
      current = null;
    }
    final currentType = current is Map ? current['type'] : null;
    if (currentType != category.detailsType) {
      _details.text = _json.convert(category.detailsTemplate());
    }
  }

  Item _build() {
    final item = Map<String, dynamic>.from(_original)
      ..['id'] = _id.text.trim()
      ..['title'] = _title.text.trim()
      ..['khmerTitle'] = _khmerTitle.text.trim()
      ..['category'] = _category?.key
      ..['shortDescription'] = _shortDescription.text.trim()
      ..['description'] = _description.text.trim()
      ..['historicalEra'] = _historicalEra.text.trim()
      ..['significance'] = _significance.text.trim()
      ..['imageUrl'] = _imageUrl.text.trim()
      ..['isFeatured'] = _featured
      ..['tags'] = [for (final t in _tags.text.split(',')) if (t.trim().isNotEmpty) t.trim()]
      ..['funFacts'] = [for (final f in _funFacts.text.split('\n')) if (f.trim().isNotEmpty) f.trim()]
      ..['details'] = _decode(_details.text);
    for (final (key, controller) in [('khmer', _khmer), ('location', _location)]) {
      final value = _decode(controller.text);
      if (value == null) {
        item.remove(key);
      } else {
        item[key] = value;
      }
    }
    return item;
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(itemsRepositoryProvider);
      final item = _build();
      if (_isNew) {
        await repo.create(item);
      } else {
        await repo.update('${_original['id']}', item);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e);
        _scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New item' : 'Edit ${_original['title']}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined),
              label: const Text('Save'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (_error != null) ...[ErrorBox(error: _error!), const SizedBox(height: 16)],
                  _Section(title: 'Basics', children: [
                    _Pair(
                      _field(_id, 'ID', helper: 'e.g. kuy_teav. Apps store it, so it can\'t change later.',
                          enabled: _isNew, validator: _required),
                      DropdownButtonFormField<ItemCategory>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                        items: [for (final c in ItemCategory.values) DropdownMenuItem(value: c, child: Text(c.label))],
                        onChanged: _changeCategory,
                        validator: (c) => c == null ? 'Required' : null,
                      ),
                    ),
                    _Pair(
                      _field(_title, 'Title (English)', validator: _required),
                      _field(_khmerTitle, 'Title (Khmer)', validator: _required),
                    ),
                    _Pair(
                      _field(_historicalEra, 'Historical era', validator: _required),
                      SwitchListTile(
                        title: const Text('Featured on Home'),
                        value: _featured,
                        onChanged: (v) => setState(() => _featured = v),
                      ),
                    ),
                  ]),
                  _Section(title: 'Texts', children: [
                    _field(_shortDescription, 'Short description', validator: _required),
                    _field(_description, 'Description', lines: 5, validator: _required),
                    _field(_significance, 'Why it matters', lines: 3, validator: _required),
                    _field(_funFacts, 'Fun facts', helper: 'One per line', lines: 4),
                    _field(_tags, 'Tags', helper: 'Separate with commas'),
                  ]),
                  _Section(title: 'Photo', children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: _field(_imageUrl, 'Image URL', validator: _required)),
                      const SizedBox(width: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 120,
                          height: 80,
                          child: _imageUrl.text.trim().isEmpty
                              ? const ColoredBox(color: Colors.black12, child: Icon(Icons.image_outlined))
                              : Image.network(_imageUrl.text.trim(), fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const ColoredBox(
                                      color: Colors.black12, child: Icon(Icons.broken_image_outlined))),
                        ),
                      ),
                    ]),
                  ]),
                  _Section(title: 'Details for this category (JSON)', children: [
                    _field(_details, 'details', lines: 10, mono: true,
                        helper: _category == null
                            ? 'Pick a category to get a template'
                            : 'type must be "${_category!.detailsType}". Required: ${_category!.requiredDetails.join(', ')}',
                        validator: (v) => _jsonError(v, required: true)),
                  ]),
                  _Section(title: 'Optional (JSON)', children: [
                    _field(_khmer, 'khmer', lines: 8, mono: true,
                        helper: 'Khmer texts: shortDescription, description, significance, funFacts, details',
                        validator: _jsonError),
                    _field(_location, 'location', lines: 6, mono: true,
                        helper: 'name, province, latitude, longitude, addressDetail', validator: _jsonError),
                  ]),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? helper,
    int lines = 1,
    bool enabled = true,
    bool mono = false,
    FormFieldValidator<String>? validator,
  }) =>
      TextFormField(
        controller: controller,
        enabled: enabled,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 6,
        validator: validator,
        style: mono ? const TextStyle(fontFamily: 'monospace', fontSize: 13) : null,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          helperMaxLines: 2,
          alignLabelWithHint: lines > 1,
          border: const OutlineInputBorder(),
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: 16), child],
          ]),
        ),
      );
}

class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 600
            ? Column(children: [first, const SizedBox(height: 16), second])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: first),
                const SizedBox(width: 16),
                Expanded(child: second),
              ]),
      );
}
