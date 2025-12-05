import '../models/chat_message.dart';
import '../models/order.dart';

/// Enum representing the current connection state of the socket.
enum SocketConnectionState {
  connecting,
  connected,
  disconnected,
}

/// Abstract service interface for managing real-time socket connections.
///
/// This interface allows easy swapping between MockSocketService and a real
/// WebSocket implementation without changing the rest of the application.
abstract class SocketService {
  /// Stream of connection state changes.
  Stream<SocketConnectionState> get connectionStateStream;

  /// Stream emitting chat messages for the current live event.
  Stream<ChatMessage> get chatMessages;

  /// Stream emitting product IDs that are featured in real time.
  Stream<String> get productFeatured;

  /// Stream emitting viewer count updates.
  Stream<int> get viewerCount;

  /// Stream emitting newly created orders.
  Stream<Order> get newOrder;

  /// Current connection state.
  SocketConnectionState get connectionState;

  /// Simulates joining a live event and starting periodic updates.
  void joinLiveEvent(String eventId);

  /// Simulates leaving the current live event and stopping updates.
  void leaveLiveEvent(String eventId);

  /// Sends a chat message to the current live event.
  void sendChatMessage(String message);

  /// Allows the app to push a newly created order into the real-time stream.
  void emitNewOrder(Order order);

  /// Cleanly closes all streams and timers.
  Future<void> dispose();
}

