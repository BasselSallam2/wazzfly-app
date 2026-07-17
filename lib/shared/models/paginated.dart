/// Backend `getMany` returns `{ data: <array>, count, page, limit, ... }`.
/// Some older shapes use `data: { items|docs, pagination }` — we accept both.
class Paginated<T> {
  Paginated({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int total;

  bool get hasMore => items.length + (page - 1) * limit < total;

  static int? _asInt(Object? v) {
    if (v is num) return v.toInt();
    return null;
  }

  /// Prefer this for `GET` list responses: pass the full JSON body (`res.data`).
  static Paginated<T> fromApiEnvelope<T>(
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic>) fromMap,
  ) {
    if (body == null) {
      return Paginated<T>(items: [], page: 1, limit: 0, total: 0);
    }
    final data = body['data'];
    if (data is List) {
      final list = data
          .whereType<Map<String, dynamic>>()
          .map((e) => fromMap(e))
          .toList();
      final page = _asInt(body['page']) ?? 1;
      final limit = _asInt(body['limit']) ?? (list.isEmpty ? 1 : list.length);
      final total = _asInt(body['count']) ??
          _asInt(body['total']) ??
          list.length;
      return Paginated<T>(
        items: list,
        page: page,
        limit: limit,
        total: total,
      );
    }
    return fromJson<T>(data, fromMap);
  }

  static Paginated<T> fromJson<T>(
    Object? raw,
    T Function(Map<String, dynamic>) fromMap,
  ) {
    if (raw is List) {
      final list = raw
          .whereType<Map<String, dynamic>>()
          .map((e) => fromMap(e))
          .toList();
      return Paginated<T>(
        items: list,
        page: 1,
        limit: list.isEmpty ? 1 : list.length,
        total: list.length,
      );
    }
    final data = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final list = (data['items'] ?? data['docs'] ?? data['results'] ?? <dynamic>[]) as List;
    final pagination =
        (data['pagination'] as Map<String, dynamic>?) ?? data;

    final total = _asInt(pagination['total']) ??
        _asInt(pagination['totalDocs']) ??
        _asInt(pagination['totalCount']) ??
        _asInt(pagination['count']) ??
        list.length;

    return Paginated<T>(
      items: list
          .whereType<Map<String, dynamic>>()
          .map((e) => fromMap(e))
          .toList(),
      page: _asInt(pagination['page']) ?? 1,
      limit: _asInt(pagination['limit']) ?? list.length,
      total: total,
    );
  }
}
