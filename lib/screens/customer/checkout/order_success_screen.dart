import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../widgets/primary_button.dart';
import '../home/home_screen.dart';
import '../rating/rating_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final int orderId;
  final double amountPaid;

  const OrderSuccessScreen(
      {super.key, required this.orderId, required this.amountPaid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.black, size: 40),
              ),
              const SizedBox(height: 24),
              const Text(
                'Pesanan Anda\nberhasil dibuat.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pesanan Anda akan diproses dalam\nwaktu maksimal 30 menit',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.timer_outlined,
                                color: AppColors.textSecondary, size: 18),
                            SizedBox(width: 6),
                            Text('Perkiraan waktu',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                        Text('10 menit',
                            style: TextStyle(color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.receipt_long,
                                color: AppColors.textSecondary, size: 18),
                            SizedBox(width: 6),
                            Text('Jumlah dibayar',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                        Text(formatRupiah(amountPaid),
                            style:
                                const TextStyle(color: AppColors.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Pesan Lagi',
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => RatingScreen(orderId: orderId)),
                ),
                child: const Text('Beri nilai pesanan',
                    style: TextStyle(color: AppColors.primaryGreen)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
