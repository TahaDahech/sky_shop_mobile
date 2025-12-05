import 'package:json_annotation/json_annotation.dart';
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
  @JsonKey(name: 'products')
  final List<String> productIds;
  final String? featuredProduct;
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
    required this.productIds,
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
    if (productIds.isEmpty) {
      throw ArgumentError('LiveEvent must have at least one product');
    }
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
    List<String>? productIds,
    String? featuredProduct,
    int? viewerCount,
    String? streamUrl,
    String? replayUrl,
    String? thumbnailUrl,
  }) {
    final testSeller = seller ?? Seller.test();
    final testProductIds = productIds ?? ['product_1'];
    return LiveEvent(
      id: id ?? 'event_1',
      title: title ?? 'Test Live Event',
      description: description ?? 'This is a test live shopping event',
      startTime: startTime ?? DateTime.now(),
      endTime: endTime,
      status: status ?? LiveEventStatus.scheduled,
      seller: testSeller,
      productIds: testProductIds,
      featuredProduct: featuredProduct,
      viewerCount: viewerCount ?? 0,
      streamUrl: streamUrl,
      replayUrl: replayUrl,
      thumbnailUrl: thumbnailUrl ?? 'https://example.com/thumbnail.jpg',
    );
  }

  /// Getter for backward compatibility (returns productIds as products).
  @Deprecated('Use productIds instead')
  List<String> get products => productIds;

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

