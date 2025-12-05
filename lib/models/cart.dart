import 'package:json_annotation/json_annotation.dart';
import 'order.dart';

part 'cart.g.dart';

/// Single item in the user's cart.
@JsonSerializable()
class CartItem {
  final String id;
  final String productId;
  final int quantity;
  final SelectedVariations selectedVariations;

  const CartItem({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.selectedVariations,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('CartItem id cannot be empty');
    }
    if (productId.isEmpty) {
      throw ArgumentError('CartItem productId cannot be empty');
    }
    if (quantity <= 0) {
      throw ArgumentError('CartItem quantity must be greater than 0');
    }
    selectedVariations.validate();
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Handle null selectedVariations
    final selectedVariationsJson = json['selectedVariations'];
    if (selectedVariationsJson == null) {
      // Create CartItem with empty variations
      return CartItem(
        id: json['id'] as String,
        productId: json['productId'] as String,
        quantity: (json['quantity'] as num).toInt(),
        selectedVariations: const SelectedVariations(values: {}),
      );
    }
    // Use the generated fromJson for normal case
    return _$CartItemFromJson(json);
  }

  Map<String, dynamic> toJson() => _$CartItemToJson(this);

  /// Factory for creating test data.
  factory CartItem.test({
    String? id,
    String? productId,
    int? quantity,
    SelectedVariations? selectedVariations,
  }) {
    return CartItem(
      id: id ?? 'cart_item_1',
      productId: productId ?? 'product_1',
      quantity: quantity ?? 1,
      selectedVariations: selectedVariations ?? SelectedVariations.test(),
    );
  }

  /// Creates a copy with updated fields.
  CartItem copyWith({
    String? id,
    String? productId,
    int? quantity,
    SelectedVariations? selectedVariations,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      selectedVariations: selectedVariations ?? this.selectedVariations,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          productId == other.productId &&
          quantity == other.quantity;

  @override
  int get hashCode => id.hashCode ^ productId.hashCode ^ quantity.hashCode;

  @override
  String toString() => 'CartItem(id: $id, productId: $productId, quantity: $quantity)';
}

/// Cart model for a single user.
@JsonSerializable()
class Cart {
  final String userId;
  final List<CartItem> items;
  final DateTime updatedAt;

  const Cart({
    required this.userId,
    required this.items,
    required this.updatedAt,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (userId.isEmpty) {
      throw ArgumentError('Cart userId cannot be empty');
    }
    for (final item in items) {
      item.validate();
    }
  }

  factory Cart.fromJson(Map<String, dynamic> json) => _$CartFromJson(json);

  Map<String, dynamic> toJson() => _$CartToJson(this);

  /// Factory for creating test data.
  factory Cart.test({
    String? userId,
    List<CartItem>? items,
    DateTime? updatedAt,
  }) {
    return Cart(
      userId: userId ?? 'user_1',
      items: items ?? [],
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Creates a copy with updated fields.
  Cart copyWith({
    String? userId,
    List<CartItem>? items,
    DateTime? updatedAt,
  }) {
    return Cart(
      userId: userId ?? this.userId,
      items: items ?? this.items,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Calculates the total number of items in the cart.
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  /// Checks if the cart is empty.
  bool get isEmpty => items.isEmpty;

  /// Checks if the cart is not empty.
  bool get isNotEmpty => items.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cart &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          items.length == other.items.length;

  @override
  int get hashCode => userId.hashCode ^ items.length.hashCode;

  @override
  String toString() => 'Cart(userId: $userId, items: ${items.length}, updatedAt: $updatedAt)';
}

