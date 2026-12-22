// STEP 4: FAKE SERVER
//
// Plays the backend. It answers in the WRAPPED form, like many real
// backends:
//
//   {"status": true,  "message": "Product added", "data": {...}}
//   {"status": true,  "message": "…", "data": [...], "meta": {"current_page": 1, …}}
//   {"status": false, "message": "A product with this name already exists."}
//
// It reads the same query / body / id a real server would get.
// Delete this file when the real backend is ready.

import 'package:mybase/core/result/result.dart';

class ProductsFakeServer {
  ProductsFakeServer._();

  static final instance = ProductsFakeServer._();

  int _nextId = 9;

  /// The "database": rows with the server's names.
  final List<Map<String, dynamic>> _table = [
    {
      'id': 1,
      'title': 'Margherita',
      'price_egp': 120,
      'category': 'pizza',
      'in_stock': true,
    },
    {
      'id': 2,
      'title': 'Pepperoni',
      'price_egp': 160,
      'category': 'pizza',
      'in_stock': true,
    },
    {
      'id': 3,
      'title': 'Chicken Ranch',
      'price_egp': 175,
      'category': 'pizza',
      'in_stock': false,
    },
    {
      'id': 4,
      'title': 'Classic Burger',
      'price_egp': 140,
      'category': 'burgers',
      'in_stock': true,
    },
    {
      'id': 5,
      'title': 'Double Cheese',
      'price_egp': 190,
      'category': 'burgers',
      'in_stock': true,
    },
    {
      'id': 6,
      'title': 'Mango Juice',
      'price_egp': 45,
      'category': 'drinks',
      'in_stock': true,
    },
    {
      'id': 7,
      'title': 'Iced Coffee',
      'price_egp': 60,
      'category': 'drinks',
      'in_stock': true,
    },
    {
      'id': 8,
      'title': 'Chocolate Cake',
      'price_egp': 85,
      'category': 'desserts',
      'in_stock': true,
    },
  ];

  // ── The wrapper every answer uses ──

  Map<String, dynamic> _ok(
    String message,
    Object? data, {
    Map<String, dynamic>? meta,
  }) => {
    'status': true,
    'message': message,
    'data': data,
    if (meta != null) 'meta': meta,
  };

  /// "No" with HTTP 200: the kit turns status false into an error.
  Map<String, dynamic> _no(String message) => {
    'status': false,
    'message': message,
  };

  /// "Not found" like an HTTP 404 error.
  Map<String, dynamic> _find(int id) => _table.firstWhere(
    (p) => p['id'] == id,
    orElse: () => throw const NotFoundFailure('Product not found.'),
  );

  // ── Endpoints ──

  /// GET /products?category=…&search=…&sort=…&page=…&per_page=…
  Map<String, dynamic> getAll(Map<String, dynamic> query) {
    final category = query['category'] as String?;
    final search = (query['search'] as String? ?? '').toLowerCase();
    final list = [
      for (final p in _table)
        if ((category == null || p['category'] == category) &&
            (search.isEmpty ||
                (p['title'] as String).toLowerCase().contains(search)))
          Map<String, dynamic>.of(p),
    ];
    if (query['sort'] == 'price') {
      list.sort(
        (a, b) => (a['price_egp'] as num).compareTo(b['price_egp'] as num),
      );
    } else {
      list.sort(
        (a, b) => (a['title'] as String).compareTo(b['title'] as String),
      );
    }

    // Cut one page.
    final page = query['page'] as int? ?? 1;
    final perPage = query['per_page'] as int? ?? 10;
    final lastPage = list.isEmpty ? 1 : (list.length / perPage).ceil();
    final rows = list.skip((page - 1) * perPage).take(perPage).toList();

    return _ok(
      '${list.length} products',
      rows,
      meta: {
        'current_page': page,
        'last_page': lastPage,
        'per_page': perPage,
        'total': list.length,
      },
    );
  }

  /// GET /products/{id}
  Map<String, dynamic> getOne(int id) => _ok('OK', Map.of(_find(id)));

  /// POST /products
  Map<String, dynamic> add(Map<String, dynamic> body) {
    final title = (body['title'] as String).toLowerCase();
    if (_table.any((p) => (p['title'] as String).toLowerCase() == title)) {
      return _no('A product with this name already exists.');
    }
    final row = {...body, 'id': _nextId++};
    _table.add(row);
    return _ok('Product added', Map.of(row));
  }

  /// PATCH /products/{id}   only the sent fields change
  Map<String, dynamic> patch(int id, Map<String, dynamic> body) {
    final row = _find(id)..addAll(body);
    return _ok('Price updated', Map.of(row));
  }

  /// DELETE /products/{id}   no data, only a message
  Map<String, dynamic> delete(int id) {
    _find(id);
    _table.removeWhere((p) => p['id'] == id);
    return _ok('Product deleted', null);
  }
}
