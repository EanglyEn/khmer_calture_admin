import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../widgets/async_view.dart';

class CategoryCount {
  const CategoryCount(this.name, this.count);
  final String name;
  final int count;
}

class AdminSummary {
  const AdminSummary({
    required this.items,
    required this.records,
    required this.itemCategories,
    required this.recordCategories,
  });

  factory AdminSummary.fromJson(Map<String, dynamic> j) => AdminSummary(
        items: j['items'] as int,
        records: j['records'] as int,
        itemCategories: [
          for (final c in j['itemCategories'] as List)
            CategoryCount('${(c as Map)['displayName']}', c['count'] as int),
        ],
        recordCategories: [
          for (final c in j['recordCategories'] as List) CategoryCount('${(c as Map)['name']}', c['count'] as int),
        ],
      );

  final int items;
  final int records;
  final List<CategoryCount> itemCategories;
  final List<CategoryCount> recordCategories;
}

final summaryProvider = FutureProvider.autoDispose<AdminSummary>((ref) async {
  final json = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/api/v1/admin/summary');
  return AdminSummary.fromJson(json);
});

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, required this.onOpenItems, required this.onOpenRecords});

  final VoidCallback onOpenItems;
  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(summaryProvider),
      onRetry: () => ref.invalidate(summaryProvider),
      data: (summary) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Wrap(spacing: 16, runSpacing: 16, children: [
            _StatCard(
              icon: Icons.temple_buddhist_outlined,
              label: 'Cultural items',
              hint: 'Shown in the app and website',
              value: summary.items,
              onTap: onOpenItems,
            ),
            _StatCard(
              icon: Icons.article_outlined,
              label: 'Records',
              hint: 'Heritage records API',
              value: summary.records,
              onTap: onOpenRecords,
            ),
          ]),
          const SizedBox(height: 24),
          LayoutBuilder(builder: (context, constraints) {
            final items = _Breakdown(title: 'Items by category', counts: summary.itemCategories);
            final records = _Breakdown(title: 'Records by category', counts: summary.recordCategories);
            if (constraints.maxWidth < 900) {
              return Column(children: [items, const SizedBox(height: 16), records]);
            }
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: items),
              const SizedBox(width: 16),
              Expanded(child: records),
            ]);
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.hint,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      width: 280,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Icon(icon, size: 36, color: t.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$value', style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text(label, style: t.textTheme.titleSmall),
                  Text(hint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.title, required this.counts});

  final String title;
  final List<CategoryCount> counts;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final max = counts.fold<int>(1, (m, c) => c.count > m ? c.count : m);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final c in counts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                SizedBox(width: 170, child: Text(c.name, overflow: TextOverflow.ellipsis)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: c.count / max, minHeight: 10),
                  ),
                ),
                SizedBox(width: 36, child: Text('${c.count}', textAlign: TextAlign.end)),
              ]),
            ),
        ]),
      ),
    );
  }
}
