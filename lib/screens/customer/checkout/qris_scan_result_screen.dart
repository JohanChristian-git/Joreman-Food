import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/order.dart';
import '../../../data/repositories/order_repository.dart';
import 'payment_success_screen.dart';

class QrisScanResultScreen extends StatefulWidget {
  final String? scannedPayload;
  final int? orderId;

  const QrisScanResultScreen({
    super.key,
    this.scannedPayload,
    this.orderId,
  });

  factory QrisScanResultScreen.fromScannedPayload(String scannedPayload) {
    final raw = scannedPayload.trim();
    return QrisScanResultScreen(
      scannedPayload: raw,
      orderId: _extractOrderId(raw),
    );
  }

  static int? _extractOrderId(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);

    if (uri != null) {
      final isSupportedScheme = uri.scheme == 'joreman' ||
          uri.scheme == 'https' ||
          uri.scheme == 'http';
      if (isSupportedScheme) {
        final segments = uri.pathSegments;
        final orderIndex = segments.indexOf('order');
        if (orderIndex >= 0 && orderIndex + 1 < segments.length) {
          return int.tryParse(segments[orderIndex + 1]);
        }
      }
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map && decoded['orderId'] != null) {
        return int.tryParse(decoded['orderId'].toString());
      }
    } catch (_) {
      // ignore invalid payloads
    }

    return null;
  }

  @override
  State<QrisScanResultScreen> createState() => _QrisScanResultScreenState();
}

class _QrisScanResultScreenState extends State<QrisScanResultScreen> {
  FoodOrder? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final orderId = widget.orderId ??
        QrisScanResultScreen._extractOrderId(widget.scannedPayload ?? '');

    if (orderId == null) {
      setState(() => _isLoading = false);
      return;
    }

    final savedOrder = await OrderRepository().getById(orderId);
    if (!mounted) return;

    if (savedOrder != null) {
      setState(() {
        _order = savedOrder;
        _isLoading = false;
      });
      return;
    }

    try {
      final decoded = jsonDecode(widget.scannedPayload ?? '');
      if (decoded is Map<String, dynamic>) {
        setState(() {
          _order = FoodOrder(
            id: decoded['orderId'] as int?,
            customerName: decoded['customer'] as String? ?? 'Joreman',
            tableNumber: decoded['table'] as String? ?? 'OUT-12',
            paymentMethod: decoded['paymentMethod'] as String? ?? 'QRIS',
            total: (decoded['total'] as num?)?.toDouble() ?? 0,
            status: OrderStatus.waitingForFood,
            itemsJson: jsonEncode(decoded['items'] ?? const []),
            createdAt:
                DateTime.tryParse(decoded['createdAt'] as String? ?? '') ??
                    DateTime.now(),
          );
          _isLoading = false;
        });
        return;
      }
    } catch (_) {
      // ignore invalid JSON and show fallback notice below.
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final order = _order;

    return order == null
        ? Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Pembayaran QRIS')),
            body: const Center(
              child: Text(
                'QRIS tidak valid atau pesanan tidak ditemukan.',
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ),
          )
        : PaymentSuccessScreen(order: order, isQris: true);
  }
}
