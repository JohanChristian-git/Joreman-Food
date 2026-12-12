import 'product.dart';
import 'discount_banner.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  /// Harga satuan sebelum diskon
  double get unitPrice => product.price;

  DiscountBanner? discountBanner;

  bool get isDiscountApplied =>
      discountBanner != null && quantity >= discountBanner!.minimumQuantity;

  double? get discount => isDiscountApplied ? discountBanner!.percentage : null;

  /// Harga satuan setelah diskon (per item)
  double get discountedUnitPrice {
    if (discount == null || quantity < discountBanner!.minimumQuantity) {
      return unitPrice;
    }
    return unitPrice * (1 - discount! / 100);
  }

  /// Subtotal tanpa diskon
  double get subtotal => unitPrice * quantity;

  /// Subtotal dengan diskon untuk seluruh jumlah item.
  double get discountedSubtotal {
    if (discount == null || quantity < discountBanner!.minimumQuantity) {
      return subtotal;
    }
    return discountedUnitPrice * quantity;
  }

  /// Jumlah diskon yang dihemat
  double get discountAmount => subtotal - discountedSubtotal;

  Map<String, dynamic> toOrderItemMap() {
    return {
      'productId': product.id,
      'name': product.name,
      'price': unitPrice,
      'discount': discount,
      'discountBannerTitle': discountBanner?.title,
      'discountMinimumQuantity': discountBanner?.minimumQuantity,
      'discountedPrice': discountedUnitPrice,
      'quantity': quantity,
    };
  }
}
