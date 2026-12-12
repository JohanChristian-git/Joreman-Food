import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/formatters.dart';
import '../data/models/product.dart';
import 'product_image.dart';

/// Grid card showing a product thumbnail, name, price and an "add"
/// (or custom) trailing action button — matches the Home / Admin grids
/// in the Figma design.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onActionPressed;
  final IconData actionIcon;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onActionPressed,
    this.actionIcon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {
    final isSoldOut = product.stock <= 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image container with fixed height to prevent overflow
            SizedBox(
              height: 100,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: AppColors.surfaceLight,
                      child: ProductImage(
                        imagePath: product.imagePath,
                        category: product.category,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.star, size: 13),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSoldOut) const Positioned.fill(child: _SoldOutStamp()),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
                if (onActionPressed != null && !isSoldOut)
                  GestureDetector(
                    onTap: onActionPressed,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(actionIcon, size: 14, color: Colors.black),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SoldOutStamp extends StatelessWidget {
  const _SoldOutStamp();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.rotate(
        angle: -0.12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.red.shade700,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black38, blurRadius: 3, offset: Offset(0, 2)),
            ],
          ),
          child: const Text(
            'SOLD OUT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
