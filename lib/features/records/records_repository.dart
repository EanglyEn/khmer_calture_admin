import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../dashboard/dashboard_page.dart';
import '../items/item_catalog.dart';

class CultureRecord {
  const CultureRecord({
    this.id,
    required this.title,
    required this.category,
    this.description,
    this.province,
    this.tags = const [],
  });

  factory CultureRecord.fromJson(Map<String, dynamic> j) => CultureRecord(
        id: j['id'] as int?,
        title: j['title'] as String,
        category: RecordCategory.values.byName(j['category'] as String),
        description: j['description'] as String?,
        province: j['province'] as String?,
        tags: [for (final t in (j['tags'] as List? ?? const [])) '$t'],
      );

  final int? id;
  final String title;
  final RecordCategory category;
  final String? description;
  final String? province;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category.name,
        if (description != null && description!.isNotEmpty) 'description': description,
        if (province != null && province!.isNotEmpty) 'province': province,
        'tags': tags,
      };
}

class RecordsResult {
  const RecordsResult({required this.records, required this.total, required this.offset});

  final List<CultureRecord> records;
  final int total;
  final int offset;
}

class RecordsQuery {
  const RecordsQuery({this.text = '', this.category, this.offset = 0});

  static const pageSize = 25;

  final String text;
  final RecordCategory? category;
  final int offset;
}

final recordsQueryProvider = NotifierProvider<RecordsQueryController, RecordsQuery>(RecordsQueryController.new);

class RecordsQueryController extends Notifier<RecordsQuery> {
  @override
  RecordsQuery build() => const RecordsQuery();

  void setText(String text) => state = RecordsQuery(text: text, category: state.category);

  void setCategory(RecordCategory? category) => state = RecordsQuery(text: state.text, category: category);

  void setOffset(int offset) => state = RecordsQuery(text: state.text, category: state.category, offset: offset);
}

final recordsRepositoryProvider = Provider((ref) => RecordsRepository(ref.watch(apiClientProvider)));

final recordsPageProvider = FutureProvider.autoDispose<RecordsResult>((ref) {
  return ref.watch(recordsRepositoryProvider).list(ref.watch(recordsQueryProvider));
});

class RecordsRepository {
  const RecordsRepository(this._api);

  final ApiClient _api;

  static const _path = '/api/v1/records';

  Future<RecordsResult> list(RecordsQuery query) async {
    final json = await _api.get<Map<String, dynamic>>(_path, query: {
      if (query.text.trim().isNotEmpty) 'q': query.text.trim(),
      if (query.category != null) 'category': query.category!.name,
      'limit': RecordsQuery.pageSize,
      'offset': query.offset,
    });
    return RecordsResult(
      records: [for (final j in json['items'] as List) CultureRecord.fromJson(Map<String, dynamic>.from(j as Map))],
      total: json['total'] as int,
      offset: json['offset'] as int,
    );
  }

  Future<void> create(CultureRecord record) => _api.post<Object>(_path, record.toJson());

  Future<void> update(int id, CultureRecord record) => _api.put<Object>('$_path/$id', record.toJson());

  Future<void> delete(int id) => _api.delete('$_path/$id');
}

void refreshAfterRecordChange(WidgetRef ref) {
  ref.invalidate(recordsPageProvider);
  ref.invalidate(summaryProvider);
}
