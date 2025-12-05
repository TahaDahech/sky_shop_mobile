import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import 'auth_provider.dart';
import 'live_event_provider.dart';

/// Provider for orders service functionality.
/// Loads orders from the mock API.
/// Automatically refreshes when the user changes.
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  // Watch current user to refresh orders when user changes
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) {
    return [];
  }

  final api = ref.watch(mockApiServiceProvider);
  return api.getOrders();
});

