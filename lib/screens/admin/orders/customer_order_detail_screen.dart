import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../data/models/order.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../providers/notification_provider.dart';
import '../../../widgets/primary_button.dart';

class CustomerOrderDetailScreen extends StatefulWidget {
  final FoodOrder order;

  const CustomerOrderDetailScreen({super.key, required this.order});

  @override
  State<CustomerOrderDetailScreen> createState() =>
      _CustomerOrderDetailScreenState();
}

class _CustomerOrderDetailScreenState extends State<CustomerOrderDetailScreen> {
  late FoodOrder _order = widget.order;
  final _orderRepository = OrderRepository();
  bool _isUpdating = false;

  bool get _isCompleted => _order.status == OrderStatus.completed;

  Future<void> _advanceStatus() async {
    if (_isCompleted || _order.id == null) return;
    setState(() => _isUpdating = true);
    final next = OrderStatus.next(_order.status);
    final notificationProvider = context.read<NotificationProvider>();
    await _orderRepository.updateStatus(_order.id!, next);
    if (next == OrderStatus.orderReady) {
      await notificationProvider.add(
        'Pesanan siap diambil',
        'Pesanan #${_order.id} untuk meja ${_order.tableNumber} sudah siap. Silakan ambil pesanan Anda.',
        type: 'order',
      );
    } else if (next == OrderStatus.completed) {
      await notificationProvider.add(
        'Pesanan selesai',
        'Pesanan #${_order.id} telah selesai. Terima kasih sudah memesan di Joreman Food.',
        type: 'order',
      );
    }
    if (!mounted) return;
    setState(() {
      _order = _order.copyWith(status: next);
      _isUpdating = false;
    });
  }

  String get _buttonLabel {
    if (_order.status == OrderStatus.waitingForFood) {
      return 'Tandai siap diambil';
    }
    if (_order.status == OrderStatus.orderReady) {
      return 'Tandai selesai';
    }
    return 'Selesai';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      const Icon(Icons.fastfood, color: AppColors.primaryGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pesanan #${_order.id}',
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      Text(formatRupiah(_order.total),
                          style:
                              const TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  ..._order.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item['name']}',
                              style: const TextStyle(
                                  color: AppColors.textPrimary)),
                          Text('${item['quantity']}x',
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    );
                  }),
                  const Divider(color: AppColors.divider, height: 28),
                  _InfoRow(label: 'Nama pelanggan', value: _order.customerName),
                  _InfoRow(
                      label: 'Status saat ini',
                      value: OrderStatus.label(_order.status)),
                  _InfoRow(label: 'Nomor meja', value: _order.tableNumber),
                  _InfoRow(label: 'Total', value: formatRupiah(_order.total)),
                  _InfoRow(
                      label: 'Metode pembayaran',
                      value: _order.paymentMethod == 'Cash' ? 'Tunai' : 'QRIS'),
                  if (_order.rating != null)
                    _InfoRow(
                        label: 'Penilaian pelanggan',
                        value: '${_order.rating} / 5'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text('Perbarui Status Pesanan',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            PrimaryButton(
              label: _buttonLabel,
              isLoading: _isUpdating,
              onPressed: _isCompleted ? null : _advanceStatus,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
