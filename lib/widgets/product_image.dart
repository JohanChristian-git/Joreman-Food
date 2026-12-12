import 'dart:io';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/models/product.dart';

class ProductImage extends StatelessWidget {
  final String? imagePath;
  final String category;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double iconSize;

  const ProductImage({
    super.key,
    required this.imagePath,
    required this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconSize = 36,
  });

  IconData get _categoryIcon {
    switch (category) {
      case ProductCategory.burger:
        return Icons.lunch_dining;
      case ProductCategory.pizza:
        return Icons.local_pizza;
      case ProductCategory.donut:
        return Icons.cookie;
      case ProductCategory.drink:
        return Icons.local_drink;
      case ProductCategory.nasiGoreng:
      case ProductCategory.mieGoreng:
        return Icons.ramen_dining;
      case ProductCategory.ayam:
      case ProductCategory.sate:
        return Icons.restaurant;
      case ProductCategory.seafood:
        return Icons.set_meal;
      case ProductCategory.sup:
        return Icons.soup_kitchen;
      case ProductCategory.snack:
        return Icons.fastfood;
      case ProductCategory.dessert:
        return Icons.icecream;
      case ProductCategory.coffeeTea:
        return Icons.coffee;
      default:
        return Icons.fastfood;
    }
  }

  Widget _fallback() {
    return Center(
      child: Icon(
        _categoryIcon,
        color: AppColors.primaryGreen,
        size: iconSize,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null || path.isEmpty) return _fallback();

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    final file = File(path);
    if (!file.existsSync()) return _fallback();

    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }
}
