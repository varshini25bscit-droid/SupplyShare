/// Domain model representing a shared supply item.
class SupplyItem {
  const SupplyItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.unit = 'units',
    this.category = 'Essentials',
    this.condition = 'Sealed',
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final int quantity;
  final String unit;
  final String category;
  final String condition;
  final bool isAvailable;

  SupplyItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? unit,
    String? category,
    String? condition,
    bool? isAvailable,
  }) {
    return SupplyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'category': category,
        'condition': condition,
        'isAvailable': isAvailable,
      };

  factory SupplyItem.fromJson(Map<String, dynamic> json) {
    return SupplyItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unit: (json['unit'] ?? 'units').toString(),
      category: (json['category'] ?? 'Essentials').toString(),
      condition: (json['condition'] ?? 'Sealed').toString(),
      isAvailable: json['isAvailable'] != false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupplyItem &&
        other.id == id &&
        other.name == name &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.category == category &&
        other.condition == condition &&
        other.isAvailable == isAvailable;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, quantity, unit, category, condition, isAvailable);
}
