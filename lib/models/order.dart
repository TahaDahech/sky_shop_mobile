import 'package:json_annotation/json_annotation.dart';

part 'order.g.dart';

/// Selected variations for an order/cart line item (e.g. size, color).
@JsonSerializable()
class SelectedVariations {
  /// Key/value pairs, e.g. { "size": "M", "color": "Bleu" }
  final Map<String, String> values;

  const SelectedVariations({required this.values});

  /// Validates that variations are valid.
  void validate() {
    for (final entry in values.entries) {
      if (entry.key.isEmpty) {
        throw ArgumentError('SelectedVariations key cannot be empty');
      }
      if (entry.value.isEmpty) {
        throw ArgumentError('SelectedVariations value cannot be empty');
      }
    }
  }

  factory SelectedVariations.fromJson(Map<String, dynamic>? json) {
    // Handle null case
    if (json == null) {
      return const SelectedVariations(values: {});
    }
    
    // Handle both formats:
    // 1. New format: {'values': {...}}
    // 2. Old format: direct Map (legacy support)
    if (json.containsKey('values')) {
      final values = json['values'];
      if (values == null) {
        return const SelectedVariations(values: {});
      }
      return _$SelectedVariationsFromJson(json);
    } else {
      // Legacy format: treat the entire json as the values map
      // Or empty map if json is empty
      if (json.isEmpty) {
        return const SelectedVariations(values: {});
      }
      return SelectedVariations(
        values: Map<String, String>.from(json.map((key, value) => MapEntry(key, value.toString()))),
      );
    }
  }

  Map<String, dynamic> toJson() => _$SelectedVariationsToJson(this);

  /// Factory for creating test data.
  factory SelectedVariations.test({
    Map<String, String>? values,
  }) {
    return SelectedVariations(
      values: values ?? {'size': 'M', 'color': 'Blue'},
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectedVariations &&
          runtimeType == other.runtimeType &&
          values.toString() == other.values.toString();

  @override
  int get hashCode => values.hashCode;
}

/// Single item within an order.
@JsonSerializable()
class OrderItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;
  final SelectedVariations selectedVariations;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    required this.selectedVariations,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (productId.isEmpty) {
      throw ArgumentError('OrderItem productId cannot be empty');
    }
    if (name.isEmpty) {
      throw ArgumentError('OrderItem name cannot be empty');
    }
    if (quantity <= 0) {
      throw ArgumentError('OrderItem quantity must be greater than 0');
    }
    if (price < 0) {
      throw ArgumentError('OrderItem price cannot be negative');
    }
    selectedVariations.validate();
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);

  Map<String, dynamic> toJson() => _$OrderItemToJson(this);

  /// Factory for creating test data.
  factory OrderItem.test({
    String? productId,
    String? name,
    int? quantity,
    double? price,
    SelectedVariations? selectedVariations,
  }) {
    return OrderItem(
      productId: productId ?? 'product_1',
      name: name ?? 'Test Product',
      quantity: quantity ?? 1,
      price: price ?? 99.99,
      selectedVariations: selectedVariations ?? SelectedVariations.test(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderItem &&
          runtimeType == other.runtimeType &&
          productId == other.productId &&
          quantity == other.quantity &&
          price == other.price;

  @override
  int get hashCode => productId.hashCode ^ quantity.hashCode ^ price.hashCode;

  @override
  String toString() => 'OrderItem(productId: $productId, name: $name, quantity: $quantity)';
}

/// Shipping address for an order.
@JsonSerializable()
class ShippingAddress {
  final String name;
  final String street;
  final String city;
  final String postalCode;
  final String country;

  const ShippingAddress({
    required this.name,
    required this.street,
    required this.city,
    required this.postalCode,
    required this.country,
  });

  /// Validates that all required fields are non-empty.
  void validate() {
    if (name.isEmpty) {
      throw ArgumentError('ShippingAddress name cannot be empty');
    }
    if (street.isEmpty) {
      throw ArgumentError('ShippingAddress street cannot be empty');
    }
    if (city.isEmpty) {
      throw ArgumentError('ShippingAddress city cannot be empty');
    }
    if (postalCode.isEmpty) {
      throw ArgumentError('ShippingAddress postalCode cannot be empty');
    }
    if (country.isEmpty) {
      throw ArgumentError('ShippingAddress country cannot be empty');
    }
  }

  factory ShippingAddress.fromJson(Map<String, dynamic> json) => _$ShippingAddressFromJson(json);

  Map<String, dynamic> toJson() => _$ShippingAddressToJson(this);

  /// Factory for creating test data.
  factory ShippingAddress.test({
    String? name,
    String? street,
    String? city,
    String? postalCode,
    String? country,
  }) {
    return ShippingAddress(
      name: name ?? 'John Doe',
      street: street ?? '123 Main St',
      city: city ?? 'Paris',
      postalCode: postalCode ?? '75001',
      country: country ?? 'France',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShippingAddress &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          street == other.street &&
          city == other.city &&
          postalCode == other.postalCode &&
          country == other.country;

  @override
  int get hashCode => name.hashCode ^ street.hashCode ^ city.hashCode ^ postalCode.hashCode ^ country.hashCode;

  @override
  String toString() => 'ShippingAddress(name: $name, city: $city, country: $country)';
}

/// Order model corresponding to entries in orders.
@JsonSerializable()
class Order {
  final String id;
  final String userId;
  final String liveEventId;
  final List<OrderItem> items;
  final double subtotal;
  final double shipping;
  final double total;
  final String status;
  final DateTime createdAt;
  final ShippingAddress shippingAddress;

  const Order({
    required this.id,
    required this.userId,
    required this.liveEventId,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.shippingAddress,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('Order id cannot be empty');
    }
    if (userId.isEmpty) {
      throw ArgumentError('Order userId cannot be empty');
    }
    // liveEventId can be empty for non-live event orders
    if (items.isEmpty) {
      throw ArgumentError('Order must have at least one item');
    }
    if (subtotal < 0) {
      throw ArgumentError('Order subtotal cannot be negative');
    }
    if (shipping < 0) {
      throw ArgumentError('Order shipping cannot be negative');
    }
    if (total < 0) {
      throw ArgumentError('Order total cannot be negative');
    }
    if (status.isEmpty) {
      throw ArgumentError('Order status cannot be empty');
    }
    // Validate that total equals subtotal + shipping (with small tolerance for floating point)
    final expectedTotal = subtotal + shipping;
    if ((total - expectedTotal).abs() > 0.01) {
      throw ArgumentError('Order total must equal subtotal + shipping');
    }
    for (final item in items) {
      item.validate();
    }
    shippingAddress.validate();
  }

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

  Map<String, dynamic> toJson() => _$OrderToJson(this);

  /// Factory for creating test data.
  factory Order.test({
    String? id,
    String? userId,
    String? liveEventId,
    List<OrderItem>? items,
    double? subtotal,
    double? shipping,
    double? total,
    String? status,
    DateTime? createdAt,
    ShippingAddress? shippingAddress,
  }) {
    final testItems = items ?? [OrderItem.test()];
    final testSubtotal = subtotal ?? 99.99;
    final testShipping = shipping ?? 5.00;
    final testTotal = total ?? (testSubtotal + testShipping);
    return Order(
      id: id ?? 'order_1',
      userId: userId ?? 'user_1',
      liveEventId: liveEventId ?? 'event_1',
      items: testItems,
      subtotal: testSubtotal,
      shipping: testShipping,
      total: testTotal,
      status: status ?? 'pending',
      createdAt: createdAt ?? DateTime.now(),
      shippingAddress: shippingAddress ?? ShippingAddress.test(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Order &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          createdAt == other.createdAt;

  @override
  int get hashCode => id.hashCode ^ userId.hashCode ^ createdAt.hashCode;

  @override
  String toString() => 'Order(id: $id, userId: $userId, status: $status, total: $total)';
}

