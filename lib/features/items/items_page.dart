import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_exception.dart';
import '../../widgets/async_view.dart';
import '../../widgets/confirm_dialog.dart';
import 'item_catalog.dart';
import 'item_editor_page.dart';
import 'items_repository.dart';

class ItemsPage extends ConsumerStatefulWidget {
  const ItemsPage({super.key});

  @override
  ConsumerState<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends ConsumerState<ItemsPage> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(itemsQueryProvider.notifier).setText(text);
    });
  }

  Future<void> _edit(Item? item) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ItemEditorPage(item: item)),
    );
    if (saved == true) refreshAfterItemChange(ref);
  }

  Future<void> _delete(Item item) async {
    final id = '${item['id']}';
    if (!await confirmDelete(context, '${item['title']}')) return;
    try {
      await ref.read(itemsRepositoryProvider).delete(id);
      refreshAfterItemChange(ref);
      if (mounted) showSaved(context, 'Deleted ${item['title']}');
    } catch (e) {
      if (mounted) showSaved(context, ApiException.from(e).toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(itemsQueryProvider);
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Cultural items', style: t.textTheme.headlineMedium),
          const Spacer(),
          FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text('New item')),
        ]),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 320,
            child: TextField(
              onChanged: _search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search title, Khmer, tags, place…',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            width: 260,
            child: DropdownButtonFormField<ItemCategory?>(
              initialValue: query.category,
              isDense: true,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('All categories')),
                for (final c in ItemCategory.values) DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (c) => ref.read(itemsQueryProvider.notifier).setCategory(c),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Expanded(
          child: AsyncView(
            value: ref.watch(itemsProvider),
            onRetry: () => ref.invalidate(itemsProvider),
            data: (items) => items.isEmpty
                ? const Center(child: Text('No items match.'))
                : Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) => _ItemRow(
                        item: items[i],
                        onEdit: () => _edit(items[i]),
                        onDelete: () => _delete(items[i]),
                      ),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.onEdit, required this.onDelete});

  final Item item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final category = ItemCategory.fromKey('${item['category']}');
    final imageUrl = item['imageUrl'] as String?;
    return ListTile(
      onTap: onEdit,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 48,
          child: imageUrl == null
              ? const Icon(Icons.image_not_supported_outlined)
              : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined)),
        ),
      ),
      title: Row(children: [
        Flexible(child: Text('${item['title']}', overflow: TextOverflow.ellipsis)),
        if (item['isFeatured'] == true) ...[
          const SizedBox(width: 8),
          Icon(Icons.star, size: 16, color: t.colorScheme.primary),
        ],
      ]),
      subtitle: Text('${item['khmerTitle'] ?? ''}  ·  ${category?.label ?? item['category']}  ·  ${item['id']}',
          overflow: TextOverflow.ellipsis),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
        IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: onDelete),
      ]),
    );
  }
}
