// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SelectedVariations _$SelectedVariationsFromJson(Map<String, dynamic> json) =>
    SelectedVariations(values: Map<String, String>.from(json['values'] as Map));

Map<String, dynamic> _$SelectedVariationsToJson(SelectedVariations instance) =>
    <String, dynamic>{'values': instance.values};

OrderItem _$OrderItemFromJson(Map<String, dynamic> json) => OrderItem(
  productId: json['productId'] as String,
  name: json['name'] as String,
  quantity: (json['quantity'] as num).toInt(),
  price: (json['price'] as num).toDouble(),
  selectedVariations: SelectedVariations.fromJson(
    json['selectedVariations'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$OrderItemToJson(OrderItem instance) => <String, dynamic>{
  'productId': instance.productId,
  'name': instance.name,
  'quantity': instance.quantity,
  'price': instance.price,
  'selectedVariations': instance.selectedVariations,
};

ShippingAddress _$ShippingAddressFromJson(Map<String, dynamic> json) =>
    ShippingAddress(
      name: json['name'] as String,
      street: json['street'] as String,
      city: json['city'] as String,
      postalCode: json['postalCode'] as String,
      country: json['country'] as String,
    );

Map<String, dynamic> _$ShippingAddressToJson(ShippingAddress instance) =>
    <String, dynamic>{
      'name': instance.name,
      'street': instance.street,
      'city': instance.city,
      'postalCode': instance.postalCode,
      'country': instance.country,
    };

Order _$OrderFromJson(Map<String, dynamic> json) => Order(
  id: json['id'] as String,
  userId: json['userId'] as String,
  liveEventId: json['liveEventId'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  subtotal: (json['subtotal'] as num).toDouble(),
  shipping: (json['shipping'] as num).toDouble(),
  total: (json['total'] as num).toDouble(),
  status: json['status'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  shippingAddress: ShippingAddress.fromJson(
    json['shippingAddress'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$OrderToJson(Order instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'liveEventId': instance.liveEventId,
  'items': instance.items,
  'subtotal': instance.subtotal,
  'shipping': instance.shipping,
  'total': instance.total,
  'status': instance.status,
  'createdAt': instance.createdAt.toIso8601String(),
  'shippingAddress': instance.shippingAddress,
};
