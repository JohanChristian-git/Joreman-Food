import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../providers/notification_provider.dart';
import '../../../widgets/primary_button.dart';
import '../home/home_screen.dart';

class RatingScreen extends StatefulWidget {
  final int orderId;

  const RatingScreen({super.key, required this.orderId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _selectedStars = 0;
  final _orderRepository = OrderRepository();
  bool _isSaving = false;

  Future<void> _submitRating() async {
    if (_selectedStars == 0) return;
    setState(() => _isSaving = true);
    await _orderRepository.rateOrder(widget.orderId, _selectedStars);
    if (!mounted) return;
    await context.read<NotificationProvider>().add(
          'Penilaian tersimpan',
          'Terima kasih. Silakan pesan menu lagi kapan saja.',
          type: 'rating',
        );
    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const HomeScreen(
          message: 'Penilaian tersimpan. Silakan pesan menu lagi.',
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.black),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const HomeScreen(
                            message: 'Silakan pesan menu lagi kapan saja.',
                          ),
                        ),
                        (route) => false,
                      ),
                      child: const Icon(Icons.close,
                          color: AppColors.textMuted, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Apakah Anda menyukai makanannya?',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Beri nilai untuk membantu kami\nmeningkatkan kualitasnya',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starIndex = index + 1;
                  return IconButton(
                    onPressed: () => setState(() => _selectedStars = starIndex),
                    icon: Icon(
                      starIndex <= _selectedStars
                          ? Icons.star
                          : Icons.star_border,
                      color: AppColors.star,
                      size: 30,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: 'Beri Nilai',
                  isLoading: _isSaving,
                  onPressed: _selectedStars == 0 ? null : _submitRating,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
