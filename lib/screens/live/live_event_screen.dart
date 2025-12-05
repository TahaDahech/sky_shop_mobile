import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/live_event.dart';
import '../../models/product.dart';
import '../../providers/live_event_provider.dart';
import '../../providers/socket_provider.dart';
import '../../services/mock_socket_service.dart';
import '../../widgets/live/cart_drawer.dart';
import '../../widgets/live/chat_widget.dart';
import '../../widgets/live/event_info_card.dart';
import '../../widgets/live/product_card.dart';
import '../../widgets/live/video_player_widget.dart';

class LiveEventScreen extends ConsumerStatefulWidget {
  const LiveEventScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<LiveEventScreen> createState() => _LiveEventScreenState();
}

class _LiveEventScreenState extends ConsumerState<LiveEventScreen> {
  bool _isCartOpen = false;
  final List<({Product product, int quantity})> _cartItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final socket = ref.read(mockSocketServiceProvider);
          socket.joinLiveEvent(widget.eventId);
        } catch (e) {
          debugPrint('Error joining live event: $e');
        }
      }
    });
  }

  @override
  void dispose() {
    try {
      final socket = ref.read(mockSocketServiceProvider);
      socket.leaveLiveEvent(widget.eventId);
    } catch (e) {
      debugPrint('Error leaving live event: $e');
    }
    super.dispose();
  }

  void _toggleCart() {
    setState(() {
      _isCartOpen = !_isCartOpen;
    });
  }

  void _addToCart(Product product) {
    setState(() {
      final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        _cartItems[existingIndex] = (
          product: product,
          quantity: _cartItems[existingIndex].quantity + 1,
        );
      } else {
        _cartItems.add((product: product, quantity: 1));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ajouté au panier'),
        backgroundColor: const Color(0xFF4A9FCC),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncEvent = ref.watch(liveEventByIdProvider(widget.eventId));
    final asyncProducts = ref.watch(eventProductsProvider(widget.eventId));
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    return asyncEvent.when(
      loading: () => Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: const Center(
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF4A9FCC),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'Erreur de chargement',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$e',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
      data: (event) {
        final cartItemCount = _cartItems.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: const Color(0xFF4A9FCC),
            foregroundColor: Colors.white,
            title: Text(
              event.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: _toggleCart,
                  ),
                  if (cartItemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          cartItemCount > 99 ? '99+' : '$cartItemCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: Stack(
            children: [
              if (isTablet)
                SingleChildScrollView(
                  child: _buildTabletLayout(context, event, asyncProducts),
                )
              else
                _buildMobileLayout(context, event, asyncProducts),
              if (_isCartOpen)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _toggleCart,
                    child: Container(
                      color: Colors.black.withOpacity(0.4),
                    ),
                  ),
                ),
              if (_isCartOpen)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Material(
                      elevation: 24,
                      shadowColor: Colors.black.withOpacity(0.3),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      child: CartDrawer(
                        onClose: _toggleCart,
                        cartItems: _cartItems,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    LiveEvent event,
    AsyncValue<List<Product>> asyncProducts,
  ) {
    final socket = ref.watch(mockSocketServiceProvider);
    final isLive = event.status == LiveEventStatus.live;

    return Column(
      children: [
        // Video player
        _buildVideoPlayer(context, event, socket, isLive),
        const SizedBox(height: 16),
        // Event info
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: EventInfoCard(event: event, isWide: false),
        ),
        const SizedBox(height: 16),
        // Products and Chat tabs
        Expanded(
          child: DefaultTabController(
            length: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                    ),
                  ),
                  child: TabBar(
                    indicatorColor: const Color(0xFF4A9FCC),
                    indicatorWeight: 3,
                    labelColor: const Color(0xFF4A9FCC),
                    unselectedLabelColor: Colors.grey[600],
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    tabs: const [
                      Tab(text: 'Produits'),
                      Tab(text: 'Chat'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _ProductsSidebar(
                        event: event,
                        asyncProducts: asyncProducts,
                        onAddToCart: _addToCart,
                      ),
                      ChatWidget(socket: socket),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(
    BuildContext context,
    LiveEvent event,
    AsyncValue<List<Product>> asyncProducts,
  ) {
    final socket = ref.watch(mockSocketServiceProvider);
    final isLive = event.status == LiveEventStatus.live;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column: Video and Chat
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildVideoPlayer(context, event, socket, isLive),
                const SizedBox(height: 16),
                EventInfoCard(event: event, isWide: true),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 500),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: ChatWidget(socket: socket),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Right column: Products
          Expanded(
            flex: 1,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 800),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _ProductsSidebar(
                event: event,
                asyncProducts: asyncProducts,
                onAddToCart: _addToCart,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer(
    BuildContext context,
    LiveEvent event,
    MockSocketService socket,
    bool isLive,
  ) {
    String formatViewerCount(int count) {
      if (count >= 1000000) {
        return '${(count / 1000000).toStringAsFixed(1)}M';
      } else if (count >= 1000) {
        return '${(count / 1000).toStringAsFixed(1)}K';
      }
      return count.toString();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              VideoPlayerWidget(event: event),
              // Gradient overlay
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withOpacity(0.2),
                      ],
                      stops: const [0.0, 0.1, 0.9, 1.0],
                    ),
                  ),
                ),
              ),
              if (isLive) ...[
                // Live badge
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withOpacity(0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 6, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'EN DIRECT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Viewer count badge
                Positioned(
                  right: 12,
                  top: 12,
                  child: StreamBuilder<int>(
                    stream: socket.viewerCount,
                    builder: (context, snapshot) {
                      final count = snapshot.data ?? event.viewerCount;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.visibility,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatViewerCount(count),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductsSidebar extends ConsumerWidget {
  const _ProductsSidebar({
    required this.event,
    required this.asyncProducts,
    required this.onAddToCart,
  });

  final LiveEvent event;
  final AsyncValue<List<Product>> asyncProducts;
  final ValueChanged<Product> onAddToCart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return asyncProducts.when(
      loading: () => const Center(
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      error: (e, stackTrace) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Erreur produits',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                e.toString(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      data: (products) {
        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 64,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucun produit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          );
        }

        final featuredProductId = event.featuredProduct;
        final featured = featuredProductId != null
            ? products.firstWhere(
                (p) => p.id == featuredProductId,
                orElse: () => products.first,
              )
            : products.first;

        final regularProducts = featuredProductId != null
            ? products.where((p) => p.id != featuredProductId).toList()
            : products.skip(1).toList();

        final screenWidth = MediaQuery.of(context).size.width;
        final isSmall = screenWidth < 600;
        final padding = isSmall ? 12.0 : 20.0;

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            if (featuredProductId != null) ...[
              Container(
                padding: EdgeInsets.all(isSmall ? 8 : 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFF59E0B).withOpacity(0.1),
                      const Color(0xFFEAB308).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(isSmall ? 4 : 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.star,
                        color: Colors.white,
                        size: isSmall ? 14 : 16,
                      ),
                    ),
                    SizedBox(width: isSmall ? 6 : 10),
                    Flexible(
                      child: Text(
                        'PRODUIT VEDETTE',
                        style: TextStyle(
                          color: const Color(0xFFF59E0B),
                          fontSize: isSmall ? 11 : 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isSmall ? 12 : 16),
              ProductCard(
                product: featured,
                isFeatured: true,
                onAddToCart: () => onAddToCart(featured),
              ),
              SizedBox(height: isSmall ? 16 : 24),
            ],
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isSmall ? 6 : 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A9FCC).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: const Color(0xFF4A9FCC),
                    size: isSmall ? 18 : 20,
                  ),
                ),
                SizedBox(width: isSmall ? 8 : 12),
                Flexible(
                  child: Text(
                    'Tous les produits',
                    style: TextStyle(
                      fontSize: isSmall ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmall ? 8 : 10,
                    vertical: isSmall ? 3 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A9FCC).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${regularProducts.length}',
                    style: TextStyle(
                      color: const Color(0xFF4A9FCC),
                      fontSize: isSmall ? 12 : 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmall ? 12 : 16),
            ...regularProducts.map(
              (p) => Padding(
                padding: EdgeInsets.only(bottom: isSmall ? 8 : 12),
                child: ProductCard(
                  product: p,
                  isFeatured: false,
                  onAddToCart: () => onAddToCart(p),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

