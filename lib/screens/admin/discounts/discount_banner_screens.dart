import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/image_storage.dart';
import '../../../data/models/discount_banner.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/discount_banner_repository.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/product_image.dart';

class DiscountBannerFormScreen extends StatefulWidget {
  final DiscountBanner? banner;

  const DiscountBannerFormScreen({super.key, this.banner});

  @override
  State<DiscountBannerFormScreen> createState() =>
      _DiscountBannerFormScreenState();
}

class _DiscountBannerFormScreenState extends State<DiscountBannerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _minimumController = TextEditingController();
  final _percentageController = TextEditingController();
  final _repository = DiscountBannerRepository();
  final _imagePicker = ImagePicker();
  String _category = ProductCategory.burger;
  DateTime _startAt = DateTime.now();
  DateTime _endAt = DateTime.now().add(const Duration(days: 30));
  String? _imagePath;
  bool _isSaving = false;

  bool get _isEditing => widget.banner != null;

  @override
  void initState() {
    super.initState();
    final banner = widget.banner;
    if (banner != null) {
      _titleController.text = banner.title;
      _descriptionController.text = banner.description;
      _minimumController.text = '${banner.minimumQuantity}';
      _percentageController.text = banner.percentage.toStringAsFixed(0);
      _category = banner.category;
      _startAt = banner.startAt;
      _endAt = banner.endAt;
      _imagePath = banner.imagePath;
    }
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      final path = await saveProductImage(picked);
      if (mounted) setState(() => _imagePath = path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_endAt.isAfter(_startAt)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal selesai harus setelah mulai.')),
      );
      return;
    }
    setState(() => _isSaving = true);
    final banner = DiscountBanner(
      id: widget.banner?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      minimumQuantity: int.parse(_minimumController.text.trim()),
      percentage: double.parse(_percentageController.text.trim()),
      imagePath: _imagePath,
      startAt: _startAt,
      endAt: _endAt,
      isActive: true,
    );
    if (_isEditing) {
      await _repository.update(banner);
    } else {
      await _repository.insert(banner);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _pickDate(bool start) async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: start ? _startAt : _endAt,
    );
    if (selected == null) return;
    setState(() {
      if (start) {
        _startAt = DateTime(selected.year, selected.month, selected.day);
      } else {
        _endAt =
            DateTime(selected.year, selected.month, selected.day, 23, 59, 59);
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minimumController.dispose();
    _percentageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
          title:
              Text(_isEditing ? 'Edit Banner Diskon' : 'Buat Banner Diskon')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _imagePath == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined,
                                color: AppColors.textMuted, size: 36),
                            SizedBox(height: 8),
                            Text('Upload gambar banner',
                                style: TextStyle(color: AppColors.textMuted)),
                          ],
                        )
                      : ProductImage(
                          imagePath: _imagePath,
                          category: _category,
                          width: double.infinity,
                          height: 150,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              _label('Judul banner'),
              _text(_titleController, 'Contoh: Diskon 20% Pizza'),
              const SizedBox(height: 14),
              _label('Informasi diskon'),
              _text(_descriptionController,
                  'Contoh: Beli minimal 3 pizza dan dapatkan diskon 20%',
                  maxLines: 3),
              const SizedBox(height: 14),
              _label('Kategori makanan'),
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: ProductCategory.all
                    .where((category) =>
                        category != ProductCategory.offers &&
                        category != ProductCategory.allProducts)
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(ProductCategory.label(category)),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: _numberField(
                          _minimumController, 'Minimal jumlah', 1, 999)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _numberField(
                          _percentageController, 'Diskon (%)', 1, 100)),
                ],
              ),
              const SizedBox(height: 14),
              _dateTile('Mulai', _startAt, true),
              const SizedBox(height: 8),
              _dateTile('Berakhir', _endAt, false),
              const SizedBox(height: 24),
              PrimaryButton(
                  label: _isEditing ? 'Simpan Perubahan' : 'Buat Banner',
                  isLoading: _isSaving,
                  onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      );

  Widget _text(TextEditingController controller, String hint,
          {int maxLines = 1}) =>
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(hintText: hint),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
      );

  Widget _numberField(
          TextEditingController controller, String label, int min, int max) =>
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final number = int.tryParse(value ?? '');
          return number == null || number < min || number > max
              ? 'Nilai $min-$max'
              : null;
        },
      );

  Widget _dateTile(String label, DateTime date, bool start) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        subtitle: Text('${date.day}/${date.month}/${date.year}',
            style: const TextStyle(color: AppColors.textPrimary)),
        trailing:
            const Icon(Icons.calendar_month, color: AppColors.primaryGreen),
        onTap: () => _pickDate(start),
      );
}

class DiscountBannerAdminList extends StatefulWidget {
  const DiscountBannerAdminList({super.key});

  @override
  State<DiscountBannerAdminList> createState() =>
      _DiscountBannerAdminListState();
}

class _DiscountBannerAdminListState extends State<DiscountBannerAdminList> {
  final _repository = DiscountBannerRepository();
  List<DiscountBanner> _banners = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final banners = await _repository.getAll();
    if (mounted) setState(() => _banners = banners);
  }

  Future<void> _delete(DiscountBanner banner) async {
    if (banner.id == null) return;
    await _repository.delete(banner.id!);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Banner diskon berhasil dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_banners.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
            child: Text('Belum ada banner diskon.',
                style: TextStyle(color: AppColors.textSecondary))),
      );
    }
    return Column(
      children: _banners.map((banner) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: banner.imagePath == null
                      ? const ColoredBox(
                          color: AppColors.surfaceLight,
                          child: Icon(Icons.local_offer,
                              color: AppColors.primaryGreen, size: 30),
                        )
                      : ProductImage(
                          imagePath: banner.imagePath,
                          category: banner.category,
                          width: 88,
                          height: 88,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      banner.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      banner.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${ProductCategory.label(banner.category)}  |  Min. ${banner.minimumQuantity}  |  ${banner.percentage.toStringAsFixed(0)}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                children: [
                  _BannerActionButton(
                    tooltip: 'Edit banner',
                    icon: Icons.edit_outlined,
                    color: AppColors.primaryGreen,
                    onPressed: () async {
                      final changed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              DiscountBannerFormScreen(banner: banner),
                        ),
                      );
                      if (changed == true) {
                        await _load();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Banner diskon berhasil diperbarui.')),
                        );
                      }
                    },
                  ),
                  _BannerActionButton(
                    tooltip: 'Hapus banner',
                    icon: Icons.delete_outline,
                    color: AppColors.error,
                    onPressed: () => _delete(banner),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _BannerActionButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _BannerActionButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      visualDensity: VisualDensity.compact,
      icon: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
