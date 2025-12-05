import 'package:json_annotation/json_annotation.dart';
import 'product.dart';
import 'seller.dart';

part 'live_event.g.dart';

/// Status of a live shopping event.
enum LiveEventStatus {
  @JsonValue('scheduled')
  scheduled,
  @JsonValue('live')
  live,
  @JsonValue('ended')
  ended,
}

/// Model representing a live shopping event.
@JsonSerializable()
class LiveEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime? endTime;
  @JsonKey(name: 'status')
  final LiveEventStatus status;
  final Seller seller;
  final List<Product> products;
  final Product? featuredProduct;
  final int viewerCount;
  final String? streamUrl;
  final String? replayUrl;
  final String thumbnailUrl;

  const LiveEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    this.endTime,
    required this.status,
    required this.seller,
    required this.products,
    this.featuredProduct,
    required this.viewerCount,
    this.streamUrl,
    this.replayUrl,
    required this.thumbnailUrl,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('LiveEvent id cannot be empty');
    }
    if (title.isEmpty) {
      throw ArgumentError('LiveEvent title cannot be empty');
    }
    if (description.isEmpty) {
      throw ArgumentError('LiveEvent description cannot be empty');
    }
    if (endTime != null && endTime!.isBefore(startTime)) {
      throw ArgumentError('LiveEvent endTime cannot be before startTime');
    }
    if (viewerCount < 0) {
      throw ArgumentError('LiveEvent viewerCount cannot be negative');
    }
    if (thumbnailUrl.isEmpty) {
      throw ArgumentError('LiveEvent thumbnailUrl cannot be empty');
    }
    seller.validate();
    for (final product in products) {
      product.validate();
    }
    featuredProduct?.validate();
  }

  factory LiveEvent.fromJson(Map<String, dynamic> json) => _$LiveEventFromJson(json);

  Map<String, dynamic> toJson() => _$LiveEventToJson(this);

  /// Factory for creating test data.
  factory LiveEvent.test({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    LiveEventStatus? status,
    Seller? seller,
    List<Product>? products,
    Product? featuredProduct,
    int? viewerCount,
    String? streamUrl,
    String? replayUrl,
    String? thumbnailUrl,
  }) {
    final testSeller = seller ?? Seller.test();
    final testProducts = products ?? [Product.test()];
    return LiveEvent(
      id: id ?? 'event_1',
      title: title ?? 'Test Live Event',
      description: description ?? 'This is a test live shopping event',
      startTime: startTime ?? DateTime.now(),
      endTime: endTime,
      status: status ?? LiveEventStatus.scheduled,
      seller: testSeller,
      products: testProducts,
      featuredProduct: featuredProduct,
      viewerCount: viewerCount ?? 0,
      streamUrl: streamUrl,
      replayUrl: replayUrl,
      thumbnailUrl: thumbnailUrl ?? 'https://example.com/thumbnail.jpg',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiveEvent &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          startTime == other.startTime &&
          status == other.status;

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ startTime.hashCode ^ status.hashCode;

  @override
  String toString() => 'LiveEvent(id: $id, title: $title, status: $status)';
}

