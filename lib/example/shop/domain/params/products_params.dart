// STEP 3: PARAMS
//   toQuery() → GET, in the URL
//   toJson()  → POST / PATCH, the body
//   toPath()  → fills {id} in '/products/{id}'
// Uses the SERVER's names (title, price_egp…), like the model.

import 'package:mybase/core/base/params.dart';
import 'package:mybase/example/shop/domain/entities/product.dart';

enum ProductSort { name, price }

/// GET /products?category=pizza&search=marg&sort=price&page=1&per_page=5
class GetProductsParams extends Params {
  const GetProductsParams({
    this.category,
    this.search = '',
    this.sort = ProductSort.name,
    this.page = 1,
  });

  final ProductCategory? category;
  final String search;
  final ProductSort sort;

  /// Which page (starts at 1). The answer's pagination says if there is more.
  final int page;

  static const perPage = 5;

  @override
  Map<String, dynamic> toQuery() => {
    if (category != null) 'category': category!.key,
    if (search.trim().isNotEmpty) 'search': search.trim(),
    'sort': sort.name,
    'page': page,
    'per_page': perPage,
  };
}

/// POST /products   {"title": ..., "price_egp": ..., "category": ...}
class AddProductParams extends Params {
  const AddProductParams({
    required this.name,
    required this.price,
    required this.category,
  });

  final String name;
  final double price;
  final ProductCategory category;

  @override
  Map<String, dynamic> toJson() => {
    'title': name.trim(),
    'price_egp': price,
    'category': category.key,
    'in_stock': true,
  };
}

/// PATCH /products/{id}   {"price_egp": 99}
class UpdatePriceParams extends Params {
  const UpdatePriceParams({required this.id, required this.price});

  final int id;
  final double price;

  @override
  Map<String, dynamic> toJson() => {'price_egp': price};

  @override
  Map<String, Object> toPath() => {'id': id};
}
