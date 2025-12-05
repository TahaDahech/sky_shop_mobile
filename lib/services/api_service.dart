import '../models/cart.dart';
import '../models/category.dart';
import '../models/live_event.dart';
import '../models/notification.dart';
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

  /// Returns all categories.
  Future<List<Category>> getCategories();

  /// Returns products filtered by category.
  Future<List<Product>> getProductsByCategory(String categoryName);

  /// Searches products by name, description, or category.
  Future<List<Product>> searchProducts(String query);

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

  /// Returns all notifications for the current user.
  Future<List<AppNotification>> getNotifications();

  /// Marks a notification as read.
  Future<void> markNotificationAsRead(String notificationId);

  /// Marks all notifications as read for the current user.
  Future<void> markAllNotificationsAsRead();

  /// Deletes a notification for the current user.
  Future<bool> deleteNotification(String notificationId);

  /// Deletes all notifications for the current user.
  Future<bool> deleteAllNotifications();
}

