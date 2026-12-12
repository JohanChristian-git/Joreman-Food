import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PaymentMethodScreen extends StatefulWidget {
  final String currentMethod;

  const PaymentMethodScreen({super.key, required this.currentMethod});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  late String _selected = widget.currentMethod;

  static const _methods = ['Cash', 'QRIS'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Metode Pembayaran'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_selected),
            child: const Text('Simpan',
                style: TextStyle(color: AppColors.primaryGreen)),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        itemCount: _methods.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final method = _methods[index];
          final isSelected = _selected == method;
          return GestureDetector(
            onTap: () => setState(() => _selected = method),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    method == 'Cash' ? Icons.payments_outlined : Icons.qr_code,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(method == 'Cash' ? 'Tunai' : 'QRIS',
                        style: const TextStyle(color: AppColors.textPrimary)),
                  ),
                  Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected
                        ? AppColors.primaryGreen
                        : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
