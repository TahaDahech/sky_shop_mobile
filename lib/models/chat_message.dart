import 'package:json_annotation/json_annotation.dart';

part 'chat_message.g.dart';

/// Lightweight reply info for a chat message (used when replying to another
/// message in the thread).
@JsonSerializable()
class ChatReplyInfo {
  final String id;
  final String sender;
  final String message;

  const ChatReplyInfo({
    required this.id,
    required this.sender,
    required this.message,
  });

  /// Validates that all required fields are non-empty.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('ChatReplyInfo id cannot be empty');
    }
    if (sender.isEmpty) {
      throw ArgumentError('ChatReplyInfo sender cannot be empty');
    }
    if (message.isEmpty) {
      throw ArgumentError('ChatReplyInfo message cannot be empty');
    }
  }

  factory ChatReplyInfo.fromJson(Map<String, dynamic> json) => _$ChatReplyInfoFromJson(json);

  Map<String, dynamic> toJson() => _$ChatReplyInfoToJson(this);

  /// Factory for creating test data.
  factory ChatReplyInfo.test({
    String? id,
    String? sender,
    String? message,
  }) {
    return ChatReplyInfo(
      id: id ?? 'reply_1',
      sender: sender ?? 'John Doe',
      message: message ?? 'Original message',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatReplyInfo &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          sender == other.sender &&
          message == other.message;

  @override
  int get hashCode => id.hashCode ^ sender.hashCode ^ message.hashCode;

  @override
  String toString() => 'ChatReplyInfo(id: $id, sender: $sender)';
}

/// Single chat message for a given live event.
@JsonSerializable()
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final bool isVendor;
  final ChatReplyInfo? replyTo;
  final List<String> reactions;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    required this.isVendor,
    this.replyTo,
    required this.reactions,
  });

  /// Validates that all required fields are valid.
  void validate() {
    if (id.isEmpty) {
      throw ArgumentError('ChatMessage id cannot be empty');
    }
    if (senderId.isEmpty) {
      throw ArgumentError('ChatMessage senderId cannot be empty');
    }
    if (senderName.isEmpty) {
      throw ArgumentError('ChatMessage senderName cannot be empty');
    }
    if (message.isEmpty) {
      throw ArgumentError('ChatMessage message cannot be empty');
    }
    replyTo?.validate();
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

  /// Factory for creating test data.
  factory ChatMessage.test({
    String? id,
    String? senderId,
    String? senderName,
    String? message,
    DateTime? timestamp,
    bool? isVendor,
    ChatReplyInfo? replyTo,
    List<String>? reactions,
  }) {
    return ChatMessage(
      id: id ?? 'msg_1',
      senderId: senderId ?? 'user_1',
      senderName: senderName ?? 'John Doe',
      message: message ?? 'Hello, this is a test message!',
      timestamp: timestamp ?? DateTime.now(),
      isVendor: isVendor ?? false,
      replyTo: replyTo,
      reactions: reactions ?? [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessage &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          senderId == other.senderId &&
          timestamp == other.timestamp;

  @override
  int get hashCode => id.hashCode ^ senderId.hashCode ^ timestamp.hashCode;

  @override
  String toString() => 'ChatMessage(id: $id, sender: $senderName, timestamp: $timestamp)';
}

