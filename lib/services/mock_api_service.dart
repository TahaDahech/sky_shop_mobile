import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import '../models/cart.dart';
import '../models/category.dart';
import '../models/live_event.dart';
import '../models/notification.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'api_service.dart';
import 'storage_service.dart';

/// Exception used to simulate HTTP errors from the mock API.
class MockApiException implements Exception {
  final int statusCode;
  final String message;

  const MockApiException(this.statusCode, this.message);

  @override
  String toString() => 'MockApiException($statusCode): $message';
}

/// Mock implementation of the backend API, backed by `mock-api-data.json`.

class MockApiService implements ApiService {
  final _random = Random();

  /// Current user id used for cart and orders.
  final String currentUserId;

  /// Raw decoded JSON data from `mock-api-data.json`.
  Map<String, dynamic>? _data;

  /// In-memory cache for live events.
  List<LiveEvent>? _cachedLiveEvents;

  /// In-memory cache for products.
  List<Product>? _cachedProducts;

  /// In-memory cache for orders.
  List<Order>? _cachedOrders;

  /// In-memory cache for cart.
  Cart? _cachedCart;

  /// Storage service for persisting notifications
  final StorageService? _storageService;

  MockApiService({
    this.currentUserId = 'user_001',
    StorageService? storageService,
  }) : _storageService = storageService;

  /// Loads and caches the mock JSON data from assets.
  Future<void> _loadMockData() async {
    if (_data != null) return;

    try {
      final jsonString =
          await rootBundle.loadString('assets/mock-api-data.json');
      final decoded = json.decode(jsonString);
      if (decoded is Map<String, dynamic>) {
        _data = decoded;
      } else {
        throw Exception('Invalid JSON format: expected Map');
      }
    } catch (e) {
      throw MockApiException(
        500,
        'Failed to load mock data: $e',
      );
    }
  }

  /// Simulates network delay and randomly throws HTTP-like errors.
  ///
  /// - Simulates latency: 200-500ms
  /// - Small chance (3%) to simulate a 500 error
  /// - Small chance (2%) to simulate a 404 error for specific operations
  Future<T> _withNetworkSimulation<T>(
    Future<T> Function() body, {
    bool canReturn404 = false,
  }) async {
    // Simulated latency: 200-500ms
    final delayMs = 200 + _random.nextInt(300);
    await Future.delayed(Duration(milliseconds: delayMs));

    // Small chance to simulate a 500 error (3%)
    final dice = _random.nextDouble();
    if (dice < 0.03) {
      throw const MockApiException(500, 'Erreur serveur simulée');
    }

    // Small chance to simulate a 404 error (2%) if applicable
    if (canReturn404 && dice >= 0.03 && dice < 0.05) {
      throw const MockApiException(404, 'Ressource introuvable');
    }

    return body();
  }

  /// Returns all live events.
  Future<List<LiveEvent>> getLiveEvents() async {
    await _loadMockData();

    // Return cached data if available
    if (_cachedLiveEvents != null) {
      return _withNetworkSimulation(() async => _cachedLiveEvents!);
    }

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final eventsJson = _data!['liveEvents'] as List<dynamic>?;
      if (eventsJson == null) {
        throw const MockApiException(500, 'Aucun événement trouvé dans les données');
      }

      final events = eventsJson
          .map((e) {
            try {
              return LiveEvent.fromJson(e as Map<String, dynamic>);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing des événements: $e');
            }
          })
          .toList();

      // Cache the results
      _cachedLiveEvents = events;

      return events;
    });
  }

  /// Returns a single live event by id.
  Future<LiveEvent> getLiveEventById(String id) async {
    await _loadMockData();

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final eventsJson = _data!['liveEvents'] as List<dynamic>?;
      if (eventsJson == null) {
        throw const MockApiException(500, 'Aucun événement trouvé dans les données');
      }

      try {
        final eventJson = eventsJson
            .cast<Map<String, dynamic>>()
            .firstWhere(
              (e) => e['id'] == id,
              orElse: () => throw const MockApiException(
                404,
                'Événement introuvable',
              ),
            );
        return LiveEvent.fromJson(eventJson);
      } catch (e) {
        if (e is MockApiException) {
          rethrow;
        }
        throw MockApiException(500, 'Erreur lors de la récupération de l\'événement: $e');
      }
    }, canReturn404: true);
  }

  /// Returns all products associated with a given event id.
  Future<List<Product>> getProducts(String eventId) async {
    await _loadMockData();
    
    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final eventsJson = _data!['liveEvents'];
      final productsJson = _data!['products'];

      if (eventsJson == null || productsJson == null) {
        throw const MockApiException(500, 'Données incomplètes');
      }

      if (eventsJson is! List<dynamic> || productsJson is! List<dynamic>) {
        throw const MockApiException(500, 'Format de données invalide');
      }

      Map<String, dynamic>? eventJson;
      for (final e in eventsJson) {
        if (e is Map<String, dynamic> && e['id'] == eventId) {
          eventJson = e;
          break;
        }
      }

      if (eventJson == null) {
        throw const MockApiException(404, 'Événement introuvable');
      }

      final eventProducts = eventJson['products'];
      if (eventProducts == null || eventProducts is! List<dynamic>) {
        return <Product>[];
      }

      final productIds = <String>{};
      for (final id in eventProducts) {
        if (id is String) {
          productIds.add(id);
        }
      }

      // Debug: Check what we're looking for
      print('Event ID: $eventId');
      print('Looking for product IDs: $productIds');
      print('Total products in JSON: ${productsJson.length}');

      final filtered = <Product>[];
      for (final p in productsJson) {
        if (p is Map<String, dynamic>) {
          final productId = p['id'];
          if (productId is String) {
            if (productIds.contains(productId)) {
              try {
                filtered.add(Product.fromJson(p));
                print('✓ Found product: $productId');
              } catch (e) {
                print('✗ Error parsing product $productId: $e');
                // Skip invalid products
                continue;
              }
            } else {
              print('✗ Product $productId not in event product list');
            }
          } else {
            print('✗ Product ID is not a String: $productId (type: ${productId.runtimeType})');
          }
        }
      }

      print('Total filtered products: ${filtered.length}');
      return filtered;
    }, canReturn404: true);
  }

  /// Returns a single product by id.
  Future<Product> getProductById(String id) async {
    await _loadMockData();

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final productsJson = _data!['products'] as List<dynamic>?;
      if (productsJson == null) {
        throw const MockApiException(500, 'Aucun produit trouvé dans les données');
      }

      try {
        final productJson = productsJson
            .cast<Map<String, dynamic>>()
            .firstWhere(
              (p) => p['id'] == id,
              orElse: () => throw const MockApiException(
                404,
                'Produit introuvable',
              ),
            );
        return Product.fromJson(productJson);
      } catch (e) {
        if (e is MockApiException) {
          rethrow;
        }
        throw MockApiException(500, 'Erreur lors de la récupération du produit: $e');
      }
    }, canReturn404: true);
  }

  /// Returns all products.
  Future<List<Product>> getAllProducts() async {
    await _loadMockData();

    // Return cached products if available
    if (_cachedProducts != null) {
      return _withNetworkSimulation(() async => _cachedProducts!);
    }

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final productsJson = _data!['products'] as List<dynamic>?;
      if (productsJson == null) {
        throw const MockApiException(500, 'Aucun produit trouvé dans les données');
      }

      final products = productsJson
          .cast<Map<String, dynamic>>()
          .map((p) {
            try {
              return Product.fromJson(p);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing du produit: $e');
            }
          })
          .toList();

      // Cache the results
      _cachedProducts = products;

      return products;
    });
  }

  /// Adds a product to the current user's cart (in-memory mutation).
  ///
  /// If the product already exists in the cart, the quantity is updated.
  /// Otherwise, a new cart item is added.
  Future<Cart> addToCart(String productId, int quantity) async {
    await _loadMockData();

    if (quantity <= 0) {
      throw const MockApiException(400, 'La quantité doit être supérieure à 0');
    }

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      // Verify product exists
      final productsJson = _data!['products'] as List<dynamic>?;
      if (productsJson == null) {
        throw const MockApiException(500, 'Aucun produit trouvé dans les données');
      }

      final productExists = productsJson
          .cast<Map<String, dynamic>>()
          .any((p) => p['id'] == productId);

      if (!productExists) {
        throw const MockApiException(404, 'Produit introuvable');
      }

      // Initialize cart if needed
      _data!.putIfAbsent('cart', () {
        return {
          'userId': currentUserId,
          'items': <Map<String, dynamic>>[],
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        };
      });

      final cartJson = _data!['cart'] as Map<String, dynamic>;
      final items = (cartJson['items'] as List<dynamic>)
          .cast<Map<String, dynamic>>();

      // Try to find an existing item with the same product
      final existingIndex = items.indexWhere(
        (item) => item['productId'] == productId,
      );

      if (existingIndex != -1) {
        // Update quantity
        final existing = items[existingIndex];
        final currentQuantity = existing['quantity'] as int;
        final newQuantity = currentQuantity + quantity;
        
        if (newQuantity <= 0) {
          // Remove item if quantity becomes 0 or negative
          items.removeAt(existingIndex);
        } else {
          existing['quantity'] = newQuantity;
        }
      } else {
        // Only add new item if quantity is positive
        if (quantity > 0) {
          final newId = 'cart_item_${items.length + 1}';
          items.add({
            'id': newId,
            'productId': productId,
            'quantity': quantity,
            'selectedVariations': <String, String>{},
          });
        }
      }

      // Update timestamp
      cartJson['updatedAt'] = DateTime.now().toUtc().toIso8601String();

      // Clear cache to force refresh
      _cachedCart = null;

      // Parse and return cart
      final cart = Cart.fromJson(cartJson);
      cart.validate();
      return cart;
    });
  }

  /// Returns the current user's cart, creating an empty one if needed.
  Future<Cart> getCart() async {
    await _loadMockData();

    // Return cached cart if available
    if (_cachedCart != null) {
      return _withNetworkSimulation(() async => _cachedCart!);
    }

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      if (_data!['cart'] == null) {
        _data!['cart'] = {
          'userId': currentUserId,
          'items': <Map<String, dynamic>>[],
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        };
      }

      final cartJson = _data!['cart'] as Map<String, dynamic>;
      final cart = Cart.fromJson(cartJson);
      cart.validate();

      // Cache the cart
      _cachedCart = cart;

      return cart;
    });
  }

  /// Finalizes the current cart and creates a new order in the mock data.
  ///
  /// This operation:
  /// - Validates that the cart is not empty
  /// - Calculates totals (subtotal, shipping, total)
  /// - Creates a new order
  /// - Clears the cart
  /// - Returns the created order
  Future<Order> checkout({
    required String name,
    required String street,
    required String city,
    required String postalCode,
    required String country,
  }) async {
    await _loadMockData();

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final rawCart = _data!['cart'] as Map<String, dynamic>?;
      if (rawCart == null ||
          (rawCart['items'] as List<dynamic>?)?.isEmpty != false) {
        throw const MockApiException(400, 'Le panier est vide');
      }

      final cart = Cart.fromJson(rawCart);
      cart.validate();

      if (cart.items.isEmpty) {
        throw const MockApiException(400, 'Le panier est vide');
      }

      final productsJson = _data!['products'] as List<dynamic>?;
      if (productsJson == null) {
        throw const MockApiException(500, 'Aucun produit trouvé dans les données');
      }

      double subtotal = 0;
      final orderItems = <OrderItem>[];

      // Process each cart item
      for (final cartItem in cart.items) {
        final productJson = productsJson
            .cast<Map<String, dynamic>>()
            .firstWhere(
              (p) => p['id'] == cartItem.productId,
              orElse: () => throw MockApiException(
                404,
                'Produit ${cartItem.productId} introuvable',
              ),
            );

        // Use salePrice if available, otherwise use regular price
        final price = (productJson['salePrice'] ?? productJson['price']) as num;
        final priceDouble = price.toDouble();

        subtotal += priceDouble * cartItem.quantity;

        orderItems.add(OrderItem(
          productId: cartItem.productId,
          name: productJson['name'] as String,
          quantity: cartItem.quantity,
          price: priceDouble,
          selectedVariations: cartItem.selectedVariations,
        ));
      }

      const shipping = 5.99;
      final total = subtotal + shipping;

      final newOrderId = 'order_${DateTime.now().millisecondsSinceEpoch}';

      final shippingAddress = ShippingAddress(
        name: name,
        street: street,
        city: city,
        postalCode: postalCode,
        country: country,
      );

      final order = Order(
        id: newOrderId,
        userId: currentUserId,
        liveEventId: '',
        items: orderItems,
        subtotal: subtotal,
        shipping: shipping,
        total: total,
        status: 'pending',
        createdAt: DateTime.now(),
        shippingAddress: shippingAddress,
      );

      final orderJson = order.toJson();

      // Persist in-memory
      if (_data!['orders'] == null) {
        _data!['orders'] = <Map<String, dynamic>>[];
      }
      final ordersList = (_data!['orders'] as List<dynamic>);
      ordersList.add(orderJson);

      // Clear cart after checkout
      rawCart['items'] = <Map<String, dynamic>>[];
      rawCart['updatedAt'] = DateTime.now().toUtc().toIso8601String();

      // Clear caches
      _cachedCart = null;
      _cachedOrders = null;

      // Validate order and convert validation errors to MockApiException
      try {
        order.validate();
      } on ArgumentError catch (e) {
        throw MockApiException(400, e.message ?? 'Erreur de validation de la commande');
      }

      return order;
    });
  }

  /// Returns all orders for the current user.
  Future<List<Order>> getOrders() async {
    await _loadMockData();

    // Return cached orders if available
    if (_cachedOrders != null) {
      return _withNetworkSimulation(() async => _cachedOrders!);
    }

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final ordersJson =
          (_data!['orders'] as List<dynamic>? ?? <dynamic>[])
              .cast<Map<String, dynamic>>();

      final filtered = ordersJson
          .where((o) => o['userId'] == currentUserId)
          .map((o) {
            try {
              return Order.fromJson(o);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing de la commande: $e');
            }
          })
          .toList();

      // Cache the results
      _cachedOrders = filtered;

      return filtered;
    });
  }

  /// Returns all categories.
  Future<List<Category>> getCategories() async {
    await _loadMockData();

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final categoriesJson = _data!['categories'] as List<dynamic>?;
      if (categoriesJson == null) {
        return [];
      }

      return categoriesJson
          .cast<Map<String, dynamic>>()
          .map((c) {
            try {
              return Category.fromJson(c);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing de la catégorie: $e');
            }
          })
          .toList();
    });
  }

  /// Returns products filtered by category.
  Future<List<Product>> getProductsByCategory(String categoryName) async {
    await _loadMockData();

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final productsJson = _data!['products'] as List<dynamic>?;
      if (productsJson == null) {
        throw const MockApiException(500, 'Aucun produit trouvé dans les données');
      }

      return productsJson
          .cast<Map<String, dynamic>>()
          .where((p) => p['category'] == categoryName)
          .map((p) {
            try {
              return Product.fromJson(p);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing du produit: $e');
            }
          })
          .toList();
    });
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    await _loadMockData();

    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final productsJson = _data!['products'] as List<dynamic>?;
      if (productsJson == null) {
        throw const MockApiException(500, 'Aucun produit trouvé dans les données');
      }

      final lowerQuery = query.toLowerCase();
      return productsJson
          .cast<Map<String, dynamic>>()
          .where((p) {
            final name = (p['name'] as String? ?? '').toLowerCase();
            final description = (p['description'] as String? ?? '').toLowerCase();
            final category = (p['category'] as String? ?? '').toLowerCase();
            return name.contains(lowerQuery) ||
                description.contains(lowerQuery) ||
                category.contains(lowerQuery);
          })
          .map((p) {
            try {
              return Product.fromJson(p);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing du produit: $e');
            }
          })
          .toList();
    });
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    // Always load persisted notifications first
    final persistedNotifications = await _storageService?.loadUserNotifications(currentUserId) ?? [];
    
    // Load from assets and merge with persisted
    await _loadMockData();
    return _withNetworkSimulation(() async {
      if (_data == null) {
        throw const MockApiException(500, 'Données non chargées');
      }

      final notificationsJson =
          (_data!['notifications'] as List<dynamic>? ?? <dynamic>[])
              .cast<Map<String, dynamic>>();
      final apiNotifications = notificationsJson
          .where((n) => n['userId'] == currentUserId)
          .map((n) {
            try {
              return AppNotification.fromJson(n);
            } catch (e) {
              throw MockApiException(500, 'Erreur de parsing de la notification: $e');
            }
          })
          .toList();
      
      // Merge: Keep persisted notifications, add new ones from API that don't exist
      final persistedIds = persistedNotifications.map((n) => n.id).toSet();
      final newNotifications = apiNotifications
          .where((n) => !persistedIds.contains(n.id))
          .toList();
      
      // Combine: persisted + new, sorted by date (newest first)
      final allNotifications = [...persistedNotifications, ...newNotifications];
      allNotifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      // Save merged list to storage
      await _storageService?.saveUserNotifications(currentUserId, allNotifications);
      
      return allNotifications;
    });
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    // Persist read status to storage
    await _storageService?.markNotificationAsRead(currentUserId, notificationId);
  }

  @override
  Future<void> markAllNotificationsAsRead() async {
    final notifications = await getNotifications();
    final notificationIds = notifications.map((n) => n.id).toList();
    await _storageService?.markAllNotificationsAsRead(currentUserId, notificationIds);
  }

  @override
  Future<bool> deleteNotification(String notificationId) async {
    return await _storageService?.deleteUserNotification(currentUserId, notificationId) ?? false;
  }

  @override
  Future<bool> deleteAllNotifications() async {
    return await _storageService?.clearUserNotifications(currentUserId) ?? false;
  }

  /// Clears the in-memory cache.
  /// Useful for testing or forcing a refresh.
  void clearCache() {
    _cachedLiveEvents = null;
    _cachedProducts = null;
    _cachedOrders = null;
    _cachedCart = null;
  }

  /// Resets the mock data (reloads from assets).
  /// Useful for testing.
  Future<void> reset() async {
    _data = null;
    clearCache();
    await _loadMockData();
  }
}

