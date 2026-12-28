/// Domain model representing a shared supply item.
class SupplyItem {
  const SupplyItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.unit = 'units',
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final int quantity;
  final String unit;
  final bool isAvailable;

  SupplyItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? unit,
    bool? isAvailable,
  }) {
    return SupplyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isAvailable: isAvailable ?? this.isAvailable,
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
        other.isAvailable == isAvailable;
  }

  @override
  int get hashCode => Object.hash(id, name, quantity, unit, isAvailable);
}
