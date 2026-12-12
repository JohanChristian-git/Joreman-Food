/// Product categories shown in customer/admin filters and product forms.
class ProductCategory {
  static const String allProducts = 'All';
  static const String offers = 'Offers';
  static const String burger = 'Burger';
  static const String pizza = 'Pizza';
  static const String donut = 'Donut';
  static const String drink = 'Drink';
  static const String nasiGoreng = 'Nasi Goreng';
  static const String mieGoreng = 'Mie Goreng';
  static const String ayam = 'Ayam';
  static const String sate = 'Sate';
  static const String seafood = 'Seafood';
  static const String sup = 'Sup';
  static const String snack = 'Snack';
  static const String dessert = 'Dessert';
  static const String coffeeTea = 'Kopi & Teh';

  static const List<String> all = [
    allProducts,
    offers,
    burger,
    pizza,
    donut,
    drink,
    nasiGoreng,
    mieGoreng,
    ayam,
    sate,
    seafood,
    sup,
    snack,
    dessert,
    coffeeTea,
  ];

  static String label(String category) {
    switch (category) {
      case allProducts:
        return 'Semua';
      case offers:
        return 'Diskon';
      case donut:
        return 'Donat';
      case drink:
        return 'Minuman';
      case seafood:
        return 'Hidangan Laut';
      case snack:
        return 'Camilan';
      case dessert:
        return 'Hidangan Penutup';
      default:
        return category;
    }
  }
}

class Product {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String category;
  final int stock;
  final double rating;
  final int calories;
  final int prepTimeMinutes;
  final String? imagePath; // local file path, null -> placeholder icon shown
  final bool isOffer;
  final double? discount; // Optional discount percentage (0-100)

  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.stock,
    this.rating = 4.5,
    this.calories = 300,
    this.prepTimeMinutes = 15,
    this.imagePath,
    this.isOffer = false,
    this.discount,
  });

  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
    int? stock,
    double? rating,
    int? calories,
    int? prepTimeMinutes,
    String? imagePath,
    bool? isOffer,
    double? discount,
    bool clearDiscount = false,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      calories: calories ?? this.calories,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      imagePath: imagePath ?? this.imagePath,
      isOffer: isOffer ?? this.isOffer,
      discount: clearDiscount ? null : (discount ?? this.discount),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'stock': stock,
      'rating': rating,
      'calories': calories,
      'prepTimeMinutes': prepTimeMinutes,
      'imagePath': imagePath,
      'isOffer': isOffer ? 1 : 0,
      'discount': discount,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      price: (map['price'] as num).toDouble(),
      category: map['category'] as String,
      stock: map['stock'] as int? ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      calories: map['calories'] as int? ?? 300,
      prepTimeMinutes: map['prepTimeMinutes'] as int? ?? 15,
      imagePath: map['imagePath'] as String?,
      isOffer: (map['isOffer'] as int? ?? 0) == 1,
      discount: (map['discount'] as num?)?.toDouble(),
    );
  }
}
