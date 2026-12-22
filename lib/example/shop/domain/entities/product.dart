// STEP 1: ENTITY
// A product in the app. Plain Dart: no JSON, no packages.

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.inStock,
  });

  final int id;
  final String name;

  /// In Egyptian pounds.
  final double price;
  final ProductCategory category;
  final bool inStock;

  Product copyWith({double? price, bool? inStock}) => Product(
    id: id,
    name: name,
    price: price ?? this.price,
    category: category,
    inStock: inStock ?? this.inStock,
  );
}

/// The shop's categories. [key] is the name the server uses.
enum ProductCategory {
  pizza('pizza', 'Pizza'),
  burgers('burgers', 'Burgers'),
  drinks('drinks', 'Drinks'),
  desserts('desserts', 'Desserts');

  const ProductCategory(this.key, this.label);

  final String key;
  final String label;

  static ProductCategory fromKey(String key) => values.firstWhere(
    (c) => c.key == key,
    orElse: () => ProductCategory.pizza,
  );
}
