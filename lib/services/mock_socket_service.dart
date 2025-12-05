import 'dart:async';
import 'dart:math';

import '../models/chat_message.dart';
import '../models/order.dart';
import 'socket_service.dart';

/// Service that simulates a WebSocket connection using Dart Streams.
///
/// This service provides realistic simulation of real-time events for live
/// shopping events, including:
/// - Connection state management
/// - Chat messages with simulated delays
/// - Periodic viewer count updates
/// - Product featured notifications
/// - New order notifications
///
/// This is designed to be easily replaceable by a real [SocketService]
/// implementation later without changing the rest of the application.
class MockSocketService implements SocketService {
  final _random = Random();

  SocketConnectionState _connectionState = SocketConnectionState.disconnected;
  String? _currentEventId;

  // Stream controllers for different event types
  final _connectionStateController =
      StreamController<SocketConnectionState>.broadcast();
  final _chatController = StreamController<ChatMessage>.broadcast();
  final _productFeaturedController = StreamController<String>.broadcast();
  final _viewerCountController = StreamController<int>.broadcast();
  final _newOrderController = StreamController<Order>.broadcast();

  // Timers for periodic updates
  Timer? _viewerCountTimer;
  Timer? _productFeaturedTimer;
  Timer? _simulatedChatTimer;

  // Current viewer count for simulation
  int _currentViewerCount = 0;

  // List of sample user names for simulated chat messages
  final List<String> _sampleUserNames = [
    'Alice',
    'Bob',
    'Charlie',
    'Diana',
    'Eve',
    'Frank',
    'Grace',
    'Henry',
    'Ivy',
    'Jack',
  ];

  // List of sample chat messages for simulation
  final List<String> _sampleChatMessages = [
    'Super produit !',
    'Je vais l\'acheter !',
    'Quelle taille recommandez-vous ?',
    'Y a-t-il d\'autres couleurs ?',
    'Excellent rapport qualité-prix',
    'Combien de temps pour la livraison ?',
    'Parfait pour mon usage',
    'Je recommande !',
    'Très intéressant',
    'Merci pour la démo',
  ];

  @override
  Stream<SocketConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  @override
  Stream<ChatMessage> get chatMessages => _chatController.stream;

  @override
  Stream<String> get productFeatured => _productFeaturedController.stream;

  @override
  Stream<int> get viewerCount => _viewerCountController.stream;

  @override
  Stream<Order> get newOrder => _newOrderController.stream;

  @override
  SocketConnectionState get connectionState => _connectionState;

  /// Simulates joining a live event and starting periodic updates.
  ///
  /// This method:
  /// - Changes connection state to connecting
  /// - Simulates a handshake delay (400ms)
  /// - Changes to connected state
  /// - Starts periodic viewer count updates
  /// - Starts periodic product featured updates
  /// - Optionally starts simulated chat messages
  @override
  void joinLiveEvent(String eventId) {
    if (_connectionState == SocketConnectionState.connected &&
        _currentEventId == eventId) {
      // Already connected to this event
      return;
    }

    // Leave previous event if connected to a different one
    if (_currentEventId != null && _currentEventId != eventId) {
      leaveLiveEvent(_currentEventId!);
    }

    _currentEventId = eventId;
    _setConnectionState(SocketConnectionState.connecting);

    // Simulate async handshake with network delay
    Future.delayed(const Duration(milliseconds: 400), () {
      if (_currentEventId == eventId) {
        _setConnectionState(SocketConnectionState.connected);
        _startViewerCountUpdates();
        _startProductFeaturedUpdates();
        _startSimulatedChatMessages();
      }
    });
  }

  /// Simulates leaving the current live event and stopping updates.
  ///
  /// This method:
  /// - Stops all periodic updates
  /// - Clears the current event ID
  /// - Changes connection state to disconnected
  @override
  void leaveLiveEvent(String eventId) {
    if (_currentEventId != eventId) {
      return; // Not connected to this event
    }

    _currentEventId = null;
    _stopViewerCountUpdates();
    _stopProductFeaturedUpdates();
    _stopSimulatedChatMessages();
    _setConnectionState(SocketConnectionState.disconnected);
  }

  /// Simulates sending a chat message with a small artificial delay.
  ///
  /// The delay simulates network latency and server processing time.
  /// The message is emitted through the chatMessages stream.
  @override
  void sendChatMessage(String message) {
    if (_connectionState != SocketConnectionState.connected ||
        _currentEventId == null) {
      throw StateError(
        'Cannot send message: not connected to a live event',
      );
    }

    if (message.trim().isEmpty) {
      throw ArgumentError('Message cannot be empty');
    }

    // Simulate network delay and server processing
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_connectionState == SocketConnectionState.connected &&
          _currentEventId != null) {
        final chatMessage = ChatMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          senderId: 'current_user',
          senderName: 'Vous',
          message: message.trim(),
          timestamp: DateTime.now().toUtc(),
          isVendor: false,
          replyTo: null,
          reactions: const [],
        );

        _chatController.add(chatMessage);
      }
    });
  }

  /// Allows the app to push a newly created order into the real-time stream.
  ///
  /// This is typically called after a successful checkout to notify other
  /// viewers about new orders in real-time.
  @override
  void emitNewOrder(Order order) {
    if (_connectionState == SocketConnectionState.connected) {
      _newOrderController.add(order);
    }
  }

  /// Updates the connection state and emits it through the stream.
  void _setConnectionState(SocketConnectionState state) {
    if (_connectionState != state) {
      _connectionState = state;
      _connectionStateController.add(state);
    }
  }

  /// Starts periodic viewer count updates.
  ///
  /// Simulates realistic viewer count changes:
  /// - Starts with a random count between 200-250
  /// - Updates every 5 seconds
  /// - Changes by -7 to +7 viewers each update
  /// - Clamped between 150 and 500 viewers
  void _startViewerCountUpdates() {
    _stopViewerCountUpdates();

    // Initialize with a random viewer count
    _currentViewerCount = 200 + _random.nextInt(50);
    _viewerCountController.add(_currentViewerCount);

    // Update viewer count every 5 seconds
    _viewerCountTimer = Timer.periodic(
      const Duration(seconds: 5),
      (Timer timer) {
        if (_connectionState != SocketConnectionState.connected) {
          timer.cancel();
          return;
        }

        // Simulate realistic viewer count changes
        final delta = _random.nextInt(15) - 7; // Random change between -7 and +7
        _currentViewerCount = (_currentViewerCount + delta).clamp(150, 500);
        _viewerCountController.add(_currentViewerCount);
      },
    );
  }

  /// Stops viewer count updates.
  void _stopViewerCountUpdates() {
    _viewerCountTimer?.cancel();
    _viewerCountTimer = null;
  }

  /// Starts periodic product featured updates.
  ///
  /// Simulates a product being featured every 10 seconds.
  /// Uses a pool of sample product IDs.
  void _startProductFeaturedUpdates() {
    _stopProductFeaturedUpdates();

    // Sample product IDs for simulation
    final sampleProductIds = <String>[
      'prod_001',
      'prod_002',
      'prod_003',
      'prod_004',
      'prod_005',
      'prod_006',
      'prod_007',
      'prod_008',
    ];

    // Feature a product every 10 seconds
    _productFeaturedTimer = Timer.periodic(
      const Duration(seconds: 10),
      (Timer timer) {
        if (_connectionState != SocketConnectionState.connected) {
          timer.cancel();
          return;
        }

        final productId =
            sampleProductIds[_random.nextInt(sampleProductIds.length)];
        _productFeaturedController.add(productId);
      },
    );
  }

  /// Stops product featured updates.
  void _stopProductFeaturedUpdates() {
    _productFeaturedTimer?.cancel();
    _productFeaturedTimer = null;
  }

  /// Starts simulated chat messages from other users.
  ///
  /// Simulates realistic chat activity by emitting messages periodically
  /// from different users. This helps test the chat UI without manual input.
  void _startSimulatedChatMessages() {
    _stopSimulatedChatMessages();
    _scheduleNextSimulatedMessage();
  }

  /// Schedules the next simulated chat message with a random delay.
  void _scheduleNextSimulatedMessage() {
    if (_connectionState != SocketConnectionState.connected) {
      return;
    }

    // Random delay between 8-15 seconds
    final delaySeconds = 8 + _random.nextInt(7);
    _simulatedChatTimer = Timer(
      Duration(seconds: delaySeconds),
      () {
        if (_connectionState != SocketConnectionState.connected) {
          return;
        }

        // Random chance to emit a message (70% probability)
        if (_random.nextDouble() < 0.7) {
          final userName =
              _sampleUserNames[_random.nextInt(_sampleUserNames.length)];
          final message = _sampleChatMessages[
              _random.nextInt(_sampleChatMessages.length)];

          final chatMessage = ChatMessage(
            id:
                'msg_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(10000)}',
            senderId: 'user_${_random.nextInt(100)}',
            senderName: userName,
            message: message,
            timestamp: DateTime.now().toUtc(),
            isVendor: _random.nextDouble() < 0.1, // 10% chance of vendor message
            replyTo: null,
            reactions: const [],
          );

          _chatController.add(chatMessage);
        }

        // Schedule the next message
        _scheduleNextSimulatedMessage();
      },
    );
  }

  /// Stops simulated chat messages.
  void _stopSimulatedChatMessages() {
    _simulatedChatTimer?.cancel();
    _simulatedChatTimer = null;
  }

  /// Cleanly closes all streams and timers.
  ///
  /// This method should be called when the service is no longer needed
  /// to prevent memory leaks and ensure proper cleanup.
  @override
  Future<void> dispose() async {
    _stopViewerCountUpdates();
    _stopProductFeaturedUpdates();
    _stopSimulatedChatMessages();

    _currentEventId = null;
    _setConnectionState(SocketConnectionState.disconnected);

    await _connectionStateController.close();
    await _chatController.close();
    await _productFeaturedController.close();
    await _viewerCountController.close();
    await _newOrderController.close();
  }
}

