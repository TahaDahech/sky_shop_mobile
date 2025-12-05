import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart.dart';
import '../services/api_service.dart';
import 'live_event_provider.dart';

/// Future-based provider exposing the current cart.
final cartProvider = FutureProvider<Cart>((ref) async {
  final api = ref.watch(mockApiServiceProvider);
  return api.getCart();
});

/// Provider for cart service functionality (add/remove items).
final cartServiceProvider = Provider<ApiService>((ref) {
  return ref.watch(mockApiServiceProvider);
});

