import '../models/cart.dart';
import '../models/live_event.dart';
import '../models/order.dart';
import '../models/product.dart';

/// Abstract base class for API services.
///
/// This interface allows easy swapping between MockApiService and a real API
/// implementation (e.g., using Dio) without changing the rest of the application.
abstract class ApiService {
  /// Returns all live events.
  Future<List<LiveEvent>> getLiveEvents();

  /// Returns a single live event by id.
  Future<LiveEvent> getLiveEventById(String id);

  /// Returns all products associated with a given event id.
  Future<List<Product>> getProducts(String eventId);

  /// Returns a single product by id.
  Future<Product> getProductById(String id);

  /// Returns all products.
  Future<List<Product>> getAllProducts();

  /// Adds a product to the current user's cart.
  Future<Cart> addToCart(String productId, int quantity);

  /// Returns the current user's cart.
  Future<Cart> getCart();

  /// Finalizes the current cart and creates a new order.
  Future<Order> checkout({
    required String name,
    required String street,
    required String city,
    required String postalCode,
    required String country,
  });

  /// Returns all orders for the current user.
  Future<List<Order>> getOrders();
}

