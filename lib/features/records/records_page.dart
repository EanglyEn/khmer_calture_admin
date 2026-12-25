import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_exception.dart';
import '../../widgets/async_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../items/item_catalog.dart';
import 'record_editor_dialog.dart';
import 'records_repository.dart';

class RecordsPage extends ConsumerStatefulWidget {
  const RecordsPage({super.key});

  @override
  ConsumerState<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends ConsumerState<RecordsPage> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(recordsQueryProvider.notifier).setText(text);
    });
  }

  Future<void> _edit(CultureRecord? record) async {
    final saved = await showDialog<bool>(context: context, builder: (_) => RecordEditorDialog(record: record));
    if (saved == true) refreshAfterRecordChange(ref);
  }

  Future<void> _delete(CultureRecord record) async {
    if (!await confirmDelete(context, record.title)) return;
    try {
      await ref.read(recordsRepositoryProvider).delete(record.id!);
      refreshAfterRecordChange(ref);
      if (mounted) showSaved(context, 'Deleted ${record.title}');
    } catch (e) {
      if (mounted) showSaved(context, ApiException.from(e).toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(recordsQueryProvider);
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Records', style: t.textTheme.headlineMedium),
          const Spacer(),
          FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text('New record')),
        ]),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          SizedBox(
            width: 320,
            child: TextField(
              onChanged: _search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search title, description, province, tags…',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            width: 200,
            child: DropdownButtonFormField<RecordCategory?>(
              initialValue: query.category,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('All categories')),
                for (final c in RecordCategory.values) DropdownMenuItem(value: c, child: Text(c.name)),
              ],
              onChanged: (c) => ref.read(recordsQueryProvider.notifier).setCategory(c),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Expanded(
          child: AsyncView<RecordsResult>(
            value: ref.watch(recordsPageProvider),
            onRetry: () => ref.invalidate(recordsPageProvider),
            data: (page) => page.records.isEmpty
                ? const Center(child: Text('No records match.'))
                : Column(children: [
                    Expanded(
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListView.separated(
                          itemCount: page.records.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final r = page.records[i];
                            return ListTile(
                              onTap: () => _edit(r),
                              leading: CircleAvatar(child: Text('${r.id}')),
                              title: Text(r.title),
                              subtitle: Text(
                                [r.category.name, if (r.province != null) r.province!, ...r.tags.take(3)].join('  ·  '),
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(r)),
                                IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: () => _delete(r)),
                              ]),
                            );
                          },
                        ),
                      ),
                    ),
                    _Pager(page: page, onOffset: ref.read(recordsQueryProvider.notifier).setOffset),
                  ]),
          ),
        ),
      ]),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({required this.page, required this.onOffset});

  final RecordsResult page;
  final ValueChanged<int> onOffset;

  @override
  Widget build(BuildContext context) {
    const size = RecordsQuery.pageSize;
    final from = page.offset + 1;
    final to = page.offset + page.records.length;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text('$from–$to of ${page.total}'),
        IconButton(
          tooltip: 'Previous page',
          icon: const Icon(Icons.chevron_left),
          onPressed: page.offset == 0 ? null : () => onOffset((page.offset - size).clamp(0, page.total)),
        ),
        IconButton(
          tooltip: 'Next page',
          icon: const Icon(Icons.chevron_right),
          onPressed: to >= page.total ? null : () => onOffset(page.offset + size),
        ),
      ]),
    );
  }
}
