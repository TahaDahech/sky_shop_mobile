import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

/// Model representing an authenticated user.
@JsonSerializable()
class User {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    required this.createdAt,
    this.updatedAt,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('User id cannot be empty');
    }
    if (email.isEmpty) {
      throw ArgumentError('User email cannot be empty');
    }
    if (!_isValidEmail(email)) {
      throw ArgumentError('User email must be a valid email address');
    }
    if (name.isEmpty) {
      throw ArgumentError('User name cannot be empty');
    }
    if (updatedAt != null && updatedAt!.isBefore(createdAt)) {
      throw ArgumentError('User updatedAt cannot be before createdAt');
    }
  }

  /// Simple email validation.
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  /// Factory for creating test data.
  factory User.test({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? 'user_1',
      email: email ?? 'test@example.com',
      name: name ?? 'Test User',
      avatarUrl: avatarUrl,
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt,
    );
  }

  /// Creates a copy of the user with updated fields.
  User copyWith({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ email.hashCode ^ name.hashCode;

  @override
  String toString() => 'User(id: $id, email: $email, name: $name)';
}

