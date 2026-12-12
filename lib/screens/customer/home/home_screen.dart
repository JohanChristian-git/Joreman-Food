import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/product.dart';
import '../../../data/models/discount_banner.dart';
import '../../../data/repositories/discount_banner_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../widgets/category_chip.dart';
import '../../../widgets/product_card.dart';
import '../../../widgets/product_image.dart';
import '../../role_selection/role_selection_screen.dart';
import '../cart/cart_screen.dart';
import '../notifications/notification_screen.dart';
import '../product_detail/product_detail_screen.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatefulWidget {
  final String? message;

  const HomeScreen({super.key, this.message});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _productRepository = ProductRepository();
  final _discountRepository = DiscountBannerRepository();
  String _selectedCategory = ProductCategory.allProducts;
  List<Product> _products = [];
  List<DiscountBanner> _banners = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadProducts();
    _loadBanners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().load();
    });
    if (widget.message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.message!)),
        );
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadBanners();
      _loadProducts();
    }
  }

  Future<List<Product>> _loadProducts() async {
    setState(() => _isLoading = true);
    if (_selectedCategory == ProductCategory.offers) {
      if (!mounted) return [];
      setState(() {
        _products = [];
        _isLoading = false;
      });
      return [];
    }
    final products = await _productRepository.getByCategory(_selectedCategory);
    if (!mounted) return [];
    setState(() {
      _products = products;
      _isLoading = false;
    });
    return products;
  }

  Future<void> _loadBanners() async {
    final banners = await _discountRepository.getAll(activeOnly: true);
    if (!mounted) return;
    setState(() => _banners =
        banners.where((banner) => banner.isCurrentlyActive).toList());
    context.read<CartProvider>().setDiscountBanners(_banners);
  }

  Future<void> _refreshHome() async {
    await Future.wait([
      _loadProducts(),
      _loadBanners(),
    ]);
  }

  void _selectCategory(String category) {
    setState(() => _selectedCategory = category);
    _loadProducts();
  }

  void _logout() {
    context.read<CartProvider>().clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final notifications = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshHome,
          color: AppColors.primaryGreen,
          backgroundColor: AppColors.surface,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.textPrimary),
                    tooltip: 'Keluar',
                    onPressed: _logout,
                  ),
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_none,
                                color: AppColors.textPrimary),
                            tooltip: 'Notifikasi',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const NotificationScreen()),
                            ),
                          ),
                          if (notifications.unreadCount > 0)
                            _UnreadBadge(count: notifications.unreadCount),
                        ],
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined,
                                color: AppColors.textPrimary),
                            tooltip: 'Keranjang',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const CartScreen()),
                            ),
                          ),
                          if (cart.itemCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${cart.itemCount}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const Text(
                'Selamat datang!',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Text(
                'Mau makan apa hari ini?',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppColors.textMuted, size: 20),
                      SizedBox(width: 10),
                      Text('Cari menu...',
                          style: TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ProductCategory.all.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = ProductCategory.all[index];
                    return CategoryChip(
                      label: ProductCategory.label(category),
                      isSelected: _selectedCategory == category,
                      onTap: () => _selectCategory(category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              if (_selectedCategory == ProductCategory.offers)
                if (_banners.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text('Belum ada info diskon aktif',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                else
                  ..._banners.map(
                    (banner) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => _selectCategory(banner.category),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 132),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.divider),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 118,
                                height: 132,
                                child: ProductImage(
                                  imagePath: banner.imagePath,
                                  category: banner.category,
                                  width: 118,
                                  height: 132,
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 14, 12, 14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        banner.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        banner.description,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                            height: 1.3),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${ProductCategory.label(banner.category)}  |  Min. ${banner.minimumQuantity}  |  Diskon ${banner.percentage.toStringAsFixed(0)}%',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.primaryGreen,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              _selectedCategory == ProductCategory.offers
                  ? const SizedBox.shrink()
                  : _isLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primaryGreen),
                          ),
                        )
                      : _products.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 60),
                              child: Center(
                                child: Text('Belum ada menu di kategori ini',
                                    style: TextStyle(
                                        color: AppColors.textSecondary)),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _products.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.78,
                              ),
                              itemBuilder: (context, index) {
                                final product = _products[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProductDetailScreen(product: product),
                                    ),
                                  ),
                                  onActionPressed: () {
                                    context
                                        .read<CartProvider>()
                                        .addProduct(product);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            '${product.name} ditambahkan ke keranjang'),
                                        duration:
                                            const Duration(milliseconds: 900),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;

  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 5,
      top: 4,
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: Text(
          count > 9 ? '9+' : '$count',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
