/// Page info from the server (wrapped answers with "meta").
///
/// Understands the usual names: current_page / currentPage / page,
/// last_page / lastPage / total_pages, per_page / limit, total.
///
/// ```dart
/// final r = await ShopApi.products(const GetProductsParams(page: 1));
/// r.pagination?.hasMore    // true → there is a next page
/// r.pagination?.nextPage   // 2
/// ```
class Pagination {
  const Pagination({
    required this.page,
    required this.lastPage,
    this.perPage,
    this.total,
  });

  /// This page (starts at 1).
  final int page;

  /// The last page.
  final int lastPage;

  /// Items in one page.
  final int? perPage;

  /// All items on all pages.
  final int? total;

  bool get hasMore => page < lastPage;
  int get nextPage => page + 1;

  /// null when [json] has no page info.
  static Pagination? tryParse(dynamic json) {
    if (json is! Map) return null;
    int? read(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v is num) return v.toInt();
        if (v is String && int.tryParse(v) != null) return int.parse(v);
      }
      return null;
    }

    final page = read(['current_page', 'currentPage', 'page']);
    final last = read(['last_page', 'lastPage', 'total_pages', 'totalPages']);
    if (page == null || last == null) return null;
    return Pagination(
      page: page,
      lastPage: last,
      perPage: read(['per_page', 'perPage', 'limit']),
      total: read(['total', 'total_items', 'totalItems']),
    );
  }

  @override
  String toString() => 'Pagination($page/$lastPage, total: $total)';
}
