import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/image_storage.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/product_image.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.product.name);
  late final _descriptionController =
      TextEditingController(text: widget.product.description);
  late final _stockController =
      TextEditingController(text: '${widget.product.stock}');
  late final _priceController =
      TextEditingController(text: widget.product.price.toStringAsFixed(0));
  final _productRepository = ProductRepository();
  final _imagePicker = ImagePicker();

  late String _category = widget.product.category;
  String? _imagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.product.imagePath;
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      final savedPath = await saveProductImage(picked);
      if (mounted) setState(() => _imagePath = savedPath);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final updated = widget.product.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price:
          double.tryParse(_priceController.text.trim()) ?? widget.product.price,
      category: _category,
      stock: int.tryParse(_stockController.text.trim()) ?? widget.product.stock,
      imagePath: _imagePath,
    );

    await _productRepository.update(updated);

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop(true);
  }

  Future<void> _deleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus menu?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Tindakan ini tidak dapat dibatalkan.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child:
                const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true && widget.product.id != null) {
      await _productRepository.delete(widget.product.id!);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Menu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: _deleteProduct,
          ),
        ],
      ),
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
                  height: 140,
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
                            Text('Pilih gambar dari galeri',
                                style: TextStyle(color: AppColors.textMuted)),
                          ],
                        )
                      : ProductImage(
                          imagePath: _imagePath,
                          category: _category,
                          width: double.infinity,
                          height: 140,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: ProductCategory.all
                    .where((c) =>
                        c != ProductCategory.offers &&
                        c != ProductCategory.allProducts)
                    .map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    label: Text(ProductCategory.label(cat)),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.primaryGreen,
                    labelStyle: TextStyle(
                        color:
                            selected ? Colors.black : AppColors.textSecondary),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Nama makanan'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration:
                    const InputDecoration(hintText: 'Deskripsi makanan'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Stok'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Harga'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                  label: 'Simpan Perubahan',
                  isLoading: _isSaving,
                  onPressed: _saveChanges),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Batal',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
