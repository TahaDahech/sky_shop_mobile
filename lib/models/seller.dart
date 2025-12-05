import 'package:json_annotation/json_annotation.dart';

part 'seller.g.dart';

/// Model representing a seller (vendor) in a live event.
@JsonSerializable()
class Seller {
  final String id;
  final String name;
  final String storeName;
  final String avatar;

  const Seller({
    required this.id,
    required this.name,
    required this.storeName,
    required this.avatar,
  });

  /// Validates that all required fields are non-empty.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('Seller id cannot be empty');
    }
    if (name.isEmpty) {
      throw ArgumentError('Seller name cannot be empty');
    }
    if (storeName.isEmpty) {
      throw ArgumentError('Seller storeName cannot be empty');
    }
    if (avatar.isEmpty) {
      throw ArgumentError('Seller avatar cannot be empty');
    }
  }

  factory Seller.fromJson(Map<String, dynamic> json) => _$SellerFromJson(json);

  Map<String, dynamic> toJson() => _$SellerToJson(this);

  /// Factory for creating test data.
  factory Seller.test({
    String? id,
    String? name,
    String? storeName,
    String? avatar,
  }) {
    return Seller(
      id: id ?? 'seller_1',
      name: name ?? 'John Doe',
      storeName: storeName ?? 'John\'s Store',
      avatar: avatar ?? 'https://example.com/avatar.jpg',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Seller &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          storeName == other.storeName &&
          avatar == other.avatar;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ storeName.hashCode ^ avatar.hashCode;

  @override
  String toString() => 'Seller(id: $id, name: $name, storeName: $storeName)';
}

