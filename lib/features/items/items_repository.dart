import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../dashboard/dashboard_page.dart';
import 'item_catalog.dart';

typedef Item = Map<String, dynamic>;

class ItemsQuery {
  const ItemsQuery({this.text = '', this.category});

  final String text;
  final ItemCategory? category;
}

final itemsQueryProvider = NotifierProvider<ItemsQueryController, ItemsQuery>(ItemsQueryController.new);

class ItemsQueryController extends Notifier<ItemsQuery> {
  @override
  ItemsQuery build() => const ItemsQuery();

  void setText(String text) => state = ItemsQuery(text: text, category: state.category);

  void setCategory(ItemCategory? category) => state = ItemsQuery(text: state.text, category: category);
}

final itemsRepositoryProvider = Provider((ref) => ItemsRepository(ref.watch(apiClientProvider)));

final itemsProvider = FutureProvider.autoDispose<List<Item>>((ref) {
  final query = ref.watch(itemsQueryProvider);
  return ref.watch(itemsRepositoryProvider).list(query);
});

class ItemsRepository {
  const ItemsRepository(this._api);

  final ApiClient _api;

  static const _path = '/api/v1/items';

  Future<List<Item>> list(ItemsQuery query) async {
    final json = await _api.get<List<dynamic>>(_path, query: {
      if (query.text.trim().isNotEmpty) 'q': query.text.trim(),
      if (query.category != null) 'category': query.category!.key,
    });
    return [for (final j in json) Map<String, dynamic>.from(j as Map)];
  }

  Future<Item> create(Item item) async =>
      Map<String, dynamic>.from(await _api.post<Map<String, dynamic>>(_path, item));

  Future<Item> update(String id, Item item) async =>
      Map<String, dynamic>.from(await _api.put<Map<String, dynamic>>('$_path/$id', item));

  Future<void> delete(String id) => _api.delete('$_path/$id');
}

void refreshAfterItemChange(WidgetRef ref) {
  ref.invalidate(itemsProvider);
  ref.invalidate(summaryProvider);
}
