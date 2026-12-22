// STEP 2: MODEL
// The entity + its JSON. The server's names are different from the app's:
//
//   server: {"id": 3, "title": "Margherita", "price_egp": 120,
//            "category": "pizza", "in_stock": true}
//   app:    Product(id: 3, name: 'Margherita', price: 120.0,
//                   category: ProductCategory.pizza, inStock: true)
//
// Only this file knows the server's names.

import 'package:mybase/example/shop/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.category,
    required super.inStock,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: (json['id'] as num).toInt(),
    name: json['title'] as String? ?? '',
    price: (json['price_egp'] as num? ?? 0).toDouble(),
    category: ProductCategory.fromKey(json['category'] as String? ?? ''),
    inStock: json['in_stock'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': name,
    'price_egp': price,
    'category': category.key,
    'in_stock': inStock,
  };
}
