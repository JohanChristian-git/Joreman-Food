import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../data/models/order.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../widgets/primary_button.dart';
import 'receipt_screen.dart';
import 'payment_method_screen.dart';
import 'payment_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _tableController = TextEditingController(text: 'OUT-12');
  String _paymentMethod = 'Cash';
  final _orderRepository = OrderRepository();
  bool _isPlacing = false;

  Future<void> _openPaymentMethodPicker() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => PaymentMethodScreen(currentMethod: _paymentMethod),
      ),
    );
    if (result != null) {
      setState(() => _paymentMethod = result);
    }
  }

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;

    setState(() => _isPlacing = true);

    final itemsJson = cart.items.map((e) => e.toOrderItemMap()).toList();
    final order = FoodOrder(
      customerName: 'Joreman',
      tableNumber: _tableController.text.trim().isEmpty
          ? 'OUT-12'
          : _tableController.text.trim(),
      paymentMethod: _paymentMethod,
      total: cart.total,
      status: OrderStatus.waitingForFood,
      itemsJson: jsonEncode(itemsJson),
      createdAt: DateTime.now(),
    );

    int orderId;
    try {
      orderId = await _orderRepository.insert(order);
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() => _isPlacing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
      return;
    }

    if (!mounted) return;
    await context.read<NotificationProvider>().add(
          'Pesanan sedang diproses',
          'Koki sedang menyiapkan pesanan Anda.',
          type: 'order',
        );

    cart.clear();
    setState(() => _isPlacing = false);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => _paymentMethod == 'QRIS'
            ? ReceiptScreen(order: order.copyWith(id: orderId))
            : PaymentSuccessScreen(
                order: order.copyWith(id: orderId),
                isQris: false,
              ),
      ),
    );
  }

  @override
  void dispose() {
    _tableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CheckoutTile(
              icon: Icons.table_bar,
              label: 'Nomor meja',
              value: _tableController.text,
              onTap: () async {
                final newValue =
                    await _showEditDialog('Nomor meja', _tableController.text);
                if (newValue != null) {
                  setState(() => _tableController.text = newValue);
                }
              },
            ),
            const SizedBox(height: 12),
            _CheckoutTile(
              icon: Icons.payment,
              label: 'Metode pembayaran',
              value: '${_paymentMethod == 'Cash' ? 'Tunai' : 'QRIS'} - Joreman',
              onTap: _openPaymentMethodPicker,
            ),
            const Spacer(),
            if (cart.hasDiscount) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Diskon',
                      style: TextStyle(color: AppColors.textSecondary)),
                  Text('-${formatRupiah(cart.totalDiscount)}',
                      style: const TextStyle(color: AppColors.primaryGreen)),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal',
                    style: TextStyle(color: AppColors.textSecondary)),
                Text(formatRupiah(cart.subtotal),
                    style: const TextStyle(color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800)),
                Text(formatRupiah(cart.total),
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rp',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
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
                    label: 'Buat pesanan',
                    isLoading: _isPlacing,
                    onPressed: _placeOrder,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showEditDialog(String title, String initial) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title:
            Text(title, style: const TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Simpan',
                style: TextStyle(color: AppColors.primaryGreen)),
          ),
        ],
      ),
    );
  }
}

class _CheckoutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _CheckoutTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryGreen),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                  Text(value,
                      style: const TextStyle(color: AppColors.textPrimary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
