import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/category_chip.dart';
import '../../../widgets/product_card.dart';
import '../orders/admin_orders_screen.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';
import '../discounts/discount_banner_screens.dart';

class AdminProductListScreen extends StatefulWidget {
  const AdminProductListScreen({super.key});

  @override
  State<AdminProductListScreen> createState() => _AdminProductListScreenState();
}

class _AdminProductListScreenState extends State<AdminProductListScreen> {
  final _productRepository = ProductRepository();
  String _selectedCategory = ProductCategory.allProducts;
  int _bannerRefreshKey = 0;
  List<Product> _products = [];
  bool _isLoading = true;
  int _newOrderCount = 0;
  final _orderRepository = OrderRepository();
  Timer? _orderRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadNewOrderCount();
    _orderRefreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _loadNewOrderCount(),
    );
  }

  Future<void> _loadNewOrderCount() async {
    final count = await _orderRepository.getNewOrderCount();
    if (mounted) setState(() => _newOrderCount = count);
  }

  @override
  void dispose() {
    _orderRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    final products = await _productRepository.getByCategory(_selectedCategory);
    if (!mounted) return;
    setState(() {
      _products = products;
      _isLoading = false;
    });
  }

  void _selectCategory(String category) {
    setState(() => _selectedCategory = category);
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final adminName = context.watch<AuthProvider>().adminName ?? 'Admin';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProducts,
          color: AppColors.primaryGreen,
          backgroundColor: AppColors.surface,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Panel admin',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                      Text(adminName,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.receipt_long,
                                color: AppColors.textPrimary),
                            tooltip: 'Pesanan pelanggan',
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const AdminOrdersScreen()),
                              );
                              _loadNewOrderCount();
                            },
                          ),
                          if (_newOrderCount > 0)
                            const Positioned(
                              right: 5,
                              top: 4,
                              child: _AdminOrderBadge(),
                            ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout,
                            color: AppColors.textPrimary),
                        tooltip: 'Keluar',
                        onPressed: () {
                          context.read<AuthProvider>().logout();
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ProductCategory.all.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final cat = ProductCategory.all[index];
                    return CategoryChip(
                      label: ProductCategory.label(cat),
                      isSelected: _selectedCategory == cat,
                      onTap: () => _selectCategory(cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              _selectedCategory == ProductCategory.offers
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final created = await Navigator.of(context)
                                .push<bool>(MaterialPageRoute(
                              builder: (_) => const DiscountBannerFormScreen(),
                            ));
                            if (!context.mounted) return;
                            if (created == true) {
                              setState(() => _bannerRefreshKey++);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Banner diskon berhasil dibuat.')),
                              );
                            }
                          },
                          icon: const Icon(Icons.campaign_outlined),
                          label: const Text('Buat Banner Diskon'),
                        ),
                        const SizedBox(height: 14),
                        DiscountBannerAdminList(
                          key: ValueKey(_bannerRefreshKey),
                        ),
                      ],
                    )
                  : _isLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.primaryGreen)),
                        )
                      : _products.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 60),
                              child: Center(
                                child: Text(
                                    'Belum ada menu. Tekan + untuk menambahkan.',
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
                                  actionIcon: Icons.edit,
                                  onTap: () async {
                                    final changed =
                                        await Navigator.of(context).push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditProductScreen(product: product),
                                      ),
                                    );
                                    if (!context.mounted) return;
                                    if (changed == true) {
                                      _loadProducts();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Menu berhasil diubah atau dihapus.')),
                                      );
                                    }
                                  },
                                  onActionPressed: () async {
                                    final changed =
                                        await Navigator.of(context).push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditProductScreen(product: product),
                                      ),
                                    );
                                    if (!context.mounted) return;
                                    if (changed == true) {
                                      _loadProducts();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Menu berhasil diubah atau dihapus.')),
                                      );
                                    }
                                  },
                                );
                              },
                            ),
              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.black,
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddProductScreen()),
          );
          if (!context.mounted) return;
          if (created == true) {
            _loadProducts();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Menu berhasil dibuat.')),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AdminOrderBadge extends StatelessWidget {
  const _AdminOrderBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.priority_high, color: Colors.white, size: 12),
    );
  }
}
