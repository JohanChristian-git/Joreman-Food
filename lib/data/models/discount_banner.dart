class DiscountBanner {
  final int? id;
  final String title;
  final String description;
  final String category;
  final int minimumQuantity;
  final double percentage;
  final String? imagePath;
  final DateTime startAt;
  final DateTime endAt;
  final bool isActive;

  const DiscountBanner({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.minimumQuantity,
    required this.percentage,
    this.imagePath,
    required this.startAt,
    required this.endAt,
    this.isActive = true,
  });

  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive && !now.isBefore(startAt) && !now.isAfter(endAt);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'minimumQuantity': minimumQuantity,
        'percentage': percentage,
        'imagePath': imagePath,
        'startAt': startAt.toIso8601String(),
        'endAt': endAt.toIso8601String(),
        'isActive': isActive ? 1 : 0,
      };

  factory DiscountBanner.fromMap(Map<String, dynamic> map) => DiscountBanner(
        id: map['id'] as int?,
        title: map['title'] as String,
        description: map['description'] as String,
        category: map['category'] as String,
        minimumQuantity: map['minimumQuantity'] as int,
        percentage: (map['percentage'] as num).toDouble(),
        imagePath: map['imagePath'] as String?,
        startAt: DateTime.parse(map['startAt'] as String),
        endAt: DateTime.parse(map['endAt'] as String),
        isActive: (map['isActive'] as int? ?? 1) == 1,
      );
}
