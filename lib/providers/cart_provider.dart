import 'package:flutter/foundation.dart';
import '../data/models/cart_item.dart';
import '../data/models/product.dart';
import '../data/models/discount_banner.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {}; // keyed by product.id
  List<DiscountBanner> _discountBanners = [];

  List<CartItem> get items => _items.values.toList();

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Total dengan diskon
  double get total =>
      _items.values.fold(0.0, (sum, item) => sum + item.discountedSubtotal);

  /// Total diskon yang dihemat
  double get totalDiscount =>
      _items.values.fold(0.0, (sum, item) => sum + item.discountAmount);

  /// Apakah ada diskon di keranjang
  bool get hasDiscount => totalDiscount > 0;

  bool get isEmpty => _items.isEmpty;

  void addProduct(Product product, {int quantity = 1}) {
    if (product.id == null) return;
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      final item = CartItem(product: product, quantity: quantity);
      final matches = _discountBanners.where((banner) =>
          banner.category == product.category && banner.isCurrentlyActive);
      item.discountBanner = matches.isEmpty ? null : matches.first;
      _items[product.id!] = item;
    }
    notifyListeners();
  }

  void setDiscountBanners(List<DiscountBanner> banners) {
    _discountBanners = banners;
    for (final item in _items.values) {
      final matches = _discountBanners.where((banner) =>
          banner.category == item.product.category && banner.isCurrentlyActive);
      item.discountBanner = matches.isEmpty ? null : matches.first;
    }
    notifyListeners();
  }

  void increment(int productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
      notifyListeners();
    }
  }

  void decrement(int productId) {
    if (_items.containsKey(productId)) {
      final item = _items[productId]!;
      if (item.quantity > 1) {
        item.quantity--;
      } else {
        _items.remove(productId);
      }
      notifyListeners();
    }
  }

  void removeProduct(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
