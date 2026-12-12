import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../data/models/product.dart';
import '../../../providers/cart_provider.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/product_image.dart';
import '../cart/cart_screen.dart';

class _SoldOutStamp extends StatelessWidget {
  const _SoldOutStamp();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.rotate(
        angle: -0.12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.red.shade700,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: const Text(
            'SOLD OUT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 260,
                          width: double.infinity,
                          color: AppColors.surfaceLight,
                          child: ProductImage(
                            imagePath: product.imagePath,
                            category: product.category,
                            height: 260,
                            width: double.infinity,
                            iconSize: 96,
                          ),
                        ),
                        if (product.stock <= 0)
                          const Positioned.fill(child: _SoldOutStamp()),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: CircleAvatar(
                            backgroundColor: Colors.black45,
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.white),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ),
                        const Positioned(
                          top: 12,
                          right: 12,
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.black45,
                                child: Icon(Icons.share,
                                    color: Colors.white, size: 18),
                              ),
                              SizedBox(width: 8),
                              CircleAvatar(
                                backgroundColor: Colors.black45,
                                child: Icon(Icons.favorite_border,
                                    color: Colors.white, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: AppColors.star, size: 16),
                              const SizedBox(width: 4),
                              Text('${product.rating}',
                                  style: const TextStyle(
                                      color: AppColors.textPrimary)),
                              const SizedBox(width: 16),
                              const Icon(Icons.local_fire_department,
                                  color: AppColors.textSecondary, size: 16),
                              const SizedBox(width: 4),
                              Text('${product.calories} kkal',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary)),
                              const SizedBox(width: 16),
                              const Icon(Icons.timer,
                                  color: AppColors.textSecondary, size: 16),
                              const SizedBox(width: 4),
                              Text('${product.prepTimeMinutes} menit',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            product.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            product.description,
                            style: const TextStyle(
                                color: AppColors.textSecondary, height: 1.4),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Baca selengkapnya...',
                            style: TextStyle(
                                color: AppColors.primaryGreen, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove,
                              color: AppColors.textPrimary, size: 18),
                          onPressed: () {
                            if (_quantity > 1) setState(() => _quantity--);
                          },
                        ),
                        Text('$_quantity',
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700)),
                        IconButton(
                          icon: const Icon(Icons.add,
                              color: AppColors.textPrimary, size: 18),
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Tambah ke keranjang',
                      onPressed: product.stock <= 0
                          ? null
                          : () {
                              context
                                  .read<CartProvider>()
                                  .addProduct(product, quantity: _quantity);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const CartScreen()),
                              );
                            },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 6, top: 2),
              child: Text(formatRupiah(product.price),
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}
