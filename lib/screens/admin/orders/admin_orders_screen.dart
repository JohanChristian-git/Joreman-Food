import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../data/models/order.dart';
import '../../../data/repositories/order_repository.dart';
import 'customer_order_detail_screen.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final _orderRepository = OrderRepository();
  List<FoodOrder> _orders = [];
  bool _isLoading = true;
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _orderRepository.markOrdersSeen();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final orders = await _orderRepository.getAll();
    if (!mounted) return;
    setState(() {
      _orders = orders;
      _isLoading = false;
    });
  }

  Future<void> _confirmDeleteOrder(FoodOrder order) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Hapus pesanan ini?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Pesanan #${order.id} untuk meja ${order.tableNumber} akan dihapus permanen. Apakah Anda ingin melanjutkan?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true || order.id == null) return;

    await _orderRepository.deleteById(order.id!);
    if (!mounted) return;
    setState(() {
      _selectedIds.remove(order.id);
      _selectionMode = _selectedIds.isNotEmpty;
    });
    await _loadOrders();
  }

  Future<void> _deleteSelectedOrders() async {
    if (_selectedIds.isEmpty) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Hapus pesanan terpilih?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Anda akan menghapus ${_selectedIds.length} pesanan yang dipilih. Tindakan ini tidak dapat dibatalkan.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Hapus semua',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    final ids = _selectedIds.toList();
    for (final id in ids) {
      await _orderRepository.deleteById(id);
    }

    if (!mounted) return;
    setState(() {
      _selectedIds.clear();
      _selectionMode = false;
    });
    await _loadOrders();
  }

  void _toggleSelection(FoodOrder order) {
    if (order.id == null) return;

    setState(() {
      if (_selectedIds.contains(order.id)) {
        _selectedIds.remove(order.id);
      } else {
        _selectedIds.add(order.id!);
      }
      _selectionMode = _selectedIds.isNotEmpty;
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case OrderStatus.waitingForFood:
        return AppColors.star;
      case OrderStatus.orderReady:
        return AppColors.primaryGreen;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_selectionMode ? '${_selectedIds.length} dipilih' : 'Pesanan Pelanggan'),
        actions: _selectionMode
            ? [
                IconButton(
                  onPressed: _deleteSelectedOrders,
                  icon: const Icon(Icons.delete_forever_rounded),
                  tooltip: 'Hapus terpilih',
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _selectedIds.clear();
                    _selectionMode = false;
                  }),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Batal pilih',
                ),
              ]
            : [
                IconButton(
                  onPressed: () => setState(() => _selectionMode = true),
                  icon: const Icon(Icons.checklist_rounded),
                  tooltip: 'Pilih pesanan',
                ),
              ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        color: AppColors.primaryGreen,
        backgroundColor: AppColors.surface,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGreen))
            : _orders.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text('Belum ada pesanan',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      final isSelected = _selectedIds.contains(order.id);

                      return Dismissible(
                        key: ValueKey(order.id ?? 'order-${order.createdAt.millisecondsSinceEpoch}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                        ),
                        confirmDismiss: (_) async {
                          await _confirmDeleteOrder(order);
                          return false;
                        },
                        child: GestureDetector(
                          onLongPress: () {
                            if (!_selectionMode) {
                              setState(() {
                                _selectionMode = true;
                                if (order.id != null) _selectedIds.add(order.id!);
                              });
                              return;
                            }
                            _toggleSelection(order);
                          },
                          onTap: () async {
                            if (_selectionMode) {
                              _toggleSelection(order);
                              return;
                            }

                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    CustomerOrderDetailScreen(order: order),
                              ),
                            );
                            _loadOrders();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryGreen.withValues(alpha: 0.12)
                                  : AppColors.surface,
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primaryGreen.withValues(alpha: 0.7),
                                      width: 1.2,
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          'Pesanan #${order.id} · Meja ${order.tableNumber}',
                                          style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Text(formatRupiah(order.total),
                                          style: const TextStyle(
                                              color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (_selectionMode)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: isSelected
                                          ? AppColors.primaryGreen
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _statusColor(order.status)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    OrderStatus.label(order.status),
                                    style: TextStyle(
                                        color: _statusColor(order.status),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
