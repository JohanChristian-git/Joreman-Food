import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../providers/cart_provider.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/product_image.dart';
import '../checkout/place_order_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Keranjang')),
      body: cart.isEmpty
          ? const _EmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: AppColors.divider),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: ProductImage(
                                imagePath: item.product.imagePath,
                                category: item.product.category,
                                width: 60,
                                height: 60,
                                iconSize: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name,
                                      style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  if (item.discount != null && item.discount! > 0) ...[
                                    Row(
                                      children: [
                                        Text(formatRupiah(item.unitPrice),
                                            style: const TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 12,
                                                decoration: TextDecoration.lineThrough)),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.error.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text('${item.discount!.toStringAsFixed(0)}%',
                                              style: const TextStyle(
                                                  color: AppColors.error,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    ),
                                    Text(formatRupiah(item.discountedUnitPrice),
                                        style: const TextStyle(
                                            color: AppColors.primaryGreen,
                                            fontWeight: FontWeight.bold)),
                                  ] else
                                    Text(formatRupiah(item.product.price),
                                        style: const TextStyle(
                                            color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove,
                                        size: 16, color: AppColors.textPrimary),
                                    onPressed: () => context
                                        .read<CartProvider>()
                                        .decrement(item.product.id!),
                                  ),
                                  Text('${item.quantity}',
                                      style: const TextStyle(
                                          color: AppColors.textPrimary)),
                                  IconButton(
                                    icon: const Icon(Icons.add,
                                        size: 16, color: AppColors.textPrimary),
                                    onPressed: () => context
                                        .read<CartProvider>()
                                        .increment(item.product.id!),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cart.hasDiscount) ...[
                            Text('Diskon: -${formatRupiah(cart.totalDiscount)}',
                                style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                          ],
                          const Text('Total',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12)),
                          Text(
                            formatRupiah(cart.total).replaceFirst('Rp ', ''),
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Lanjut ke pembayaran',
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const PlaceOrderScreen()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined,
              color: AppColors.textMuted, size: 56),
          SizedBox(height: 12),
          Text('Keranjang Anda kosong',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
