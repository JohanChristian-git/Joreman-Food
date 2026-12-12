import 'dart:convert';

/// Order lifecycle shown on the Admin "Customer Order" screen.
class OrderStatus {
  static const String waitingForFood = 'Waiting for food';
  static const String orderReady = 'Order ready for pickup';
  static const String completed = 'Completed';

  static const List<String> flow = [waitingForFood, orderReady, completed];

  static String label(String status) {
    switch (status) {
      case waitingForFood:
        return 'Menunggu diproses';
      case orderReady:
        return 'Siap diambil';
      case completed:
        return 'Selesai';
      default:
        return status;
    }
  }

  /// Returns the next status in the flow, or the same status if already last.
  static String next(String current) {
    final idx = flow.indexOf(current);
    if (idx == -1 || idx == flow.length - 1) return current;
    return flow[idx + 1];
  }
}

class FoodOrder {
  final int? id;
  final String customerName;
  final String tableNumber;
  final String paymentMethod;
  final double total;
  final String status;
  final String itemsJson; // JSON-encoded list of order items
  final DateTime createdAt;
  final int? rating; // 1-5 stars, null if not yet rated

  const FoodOrder({
    this.id,
    required this.customerName,
    required this.tableNumber,
    required this.paymentMethod,
    required this.total,
    required this.status,
    required this.itemsJson,
    required this.createdAt,
    this.rating,
  });

  List<Map<String, dynamic>> get items =>
      (jsonDecode(itemsJson) as List).cast<Map<String, dynamic>>();

  FoodOrder copyWith({int? id, String? status, int? rating}) {
    return FoodOrder(
      id: id ?? this.id,
      customerName: customerName,
      tableNumber: tableNumber,
      paymentMethod: paymentMethod,
      total: total,
      status: status ?? this.status,
      itemsJson: itemsJson,
      createdAt: createdAt,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'tableNumber': tableNumber,
      'paymentMethod': paymentMethod,
      'total': total,
      'status': status,
      'itemsJson': itemsJson,
      'createdAt': createdAt.toIso8601String(),
      'rating': rating,
    };
  }

  factory FoodOrder.fromMap(Map<String, dynamic> map) {
    return FoodOrder(
      id: map['id'] as int?,
      customerName: map['customerName'] as String,
      tableNumber: map['tableNumber'] as String,
      paymentMethod: map['paymentMethod'] as String,
      total: (map['total'] as num).toDouble(),
      status: map['status'] as String,
      itemsJson: map['itemsJson'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      rating: map['rating'] as int?,
    );
  }
}
