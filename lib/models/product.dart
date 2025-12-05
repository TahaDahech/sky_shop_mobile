import 'package:json_annotation/json_annotation.dart';

part 'product.g.dart';

/// Flexible variations model: keys like "size", "color", "type", "storage" map
/// to a list of possible options.
@JsonSerializable()
class ProductVariations {
  final Map<String, List<String>> options;

  const ProductVariations({required this.options});

  /// Validates that variations are valid.
  void validate() {
    for (final entry in options.entries) {
      if (entry.key.isEmpty) {
        throw ArgumentError('ProductVariations option key cannot be empty');
      }
      if (entry.value.isEmpty) {
        throw ArgumentError('ProductVariations option values cannot be empty');
      }
    }
  }

  // Override fromJson to match actual JSON structure where variations are directly a map
  factory ProductVariations.fromJson(Map<String, dynamic> json) {
    // The JSON structure has variations directly as a map (e.g., {"size": ["S", "M"], "color": ["Red"]})
    // not wrapped in an "options" key
    final map = <String, List<String>>{};
    for (final entry in json.entries) {
      if (entry.value is List) {
        map[entry.key] = (entry.value as List<dynamic>).map((e) => e.toString()).toList();
      }
    }
    return ProductVariations(options: map);
  }

  Map<String, dynamic> toJson() => _$ProductVariationsToJson(this);

  /// Factory for creating test data.
  factory ProductVariations.test({
    Map<String, List<String>>? options,
  }) {
    return ProductVariations(
      options: options ??
          {
            'size': ['S', 'M', 'L'],
            'color': ['Red', 'Blue', 'Green'],
          },
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductVariations &&
          runtimeType == other.runtimeType &&
          options.toString() == other.options.toString();

  @override
  int get hashCode => options.hashCode;
}

/// Model representing a product in the catalog.
@JsonSerializable()
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? salePrice;
  final List<String> images;
  final String thumbnail;
  final int stock;
  final ProductVariations? variations;
  final bool isFeatured;
  final DateTime? featuredAt;
  final String category;
  final double rating;
  final int reviewsCount;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.salePrice,
    required this.images,
    required this.thumbnail,
    required this.stock,
    this.variations,
    required this.isFeatured,
    this.featuredAt,
    required this.category,
    required this.rating,
    required this.reviewsCount,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('Product id cannot be empty');
    }
    if (name.isEmpty) {
      throw ArgumentError('Product name cannot be empty');
    }
    if (description.isEmpty) {
      throw ArgumentError('Product description cannot be empty');
    }
    if (price < 0) {
      throw ArgumentError('Product price cannot be negative');
    }
    if (salePrice != null && salePrice! < 0) {
      throw ArgumentError('Product salePrice cannot be negative');
    }
    if (salePrice != null && salePrice! >= price) {
      throw ArgumentError('Product salePrice must be less than price');
    }
    if (images.isEmpty) {
      throw ArgumentError('Product must have at least one image');
    }
    if (thumbnail.isEmpty) {
      throw ArgumentError('Product thumbnail cannot be empty');
    }
    if (stock < 0) {
      throw ArgumentError('Product stock cannot be negative');
    }
    if (category.isEmpty) {
      throw ArgumentError('Product category cannot be empty');
    }
    if (rating < 0 || rating > 5) {
      throw ArgumentError('Product rating must be between 0 and 5');
    }
    if (reviewsCount < 0) {
      throw ArgumentError('Product reviewsCount cannot be negative');
    }
    variations?.validate();
  }

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

  Map<String, dynamic> toJson() => _$ProductToJson(this);

  /// Factory for creating test data.
  factory Product.test({
    String? id,
    String? name,
    String? description,
    double? price,
    double? salePrice,
    List<String>? images,
    String? thumbnail,
    int? stock,
    ProductVariations? variations,
    bool? isFeatured,
    DateTime? featuredAt,
    String? category,
    double? rating,
    int? reviewsCount,
  }) {
    return Product(
      id: id ?? 'product_1',
      name: name ?? 'Test Product',
      description: description ?? 'This is a test product',
      price: price ?? 99.99,
      salePrice: salePrice,
      images: images ?? ['https://example.com/image1.jpg'],
      thumbnail: thumbnail ?? 'https://example.com/thumbnail.jpg',
      stock: stock ?? 10,
      variations: variations,
      isFeatured: isFeatured ?? false,
      featuredAt: featuredAt,
      category: category ?? 'electronics',
      rating: rating ?? 4.5,
      reviewsCount: reviewsCount ?? 10,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ price.hashCode;

  @override
  String toString() => 'Product(id: $id, name: $name, price: $price)';
}

