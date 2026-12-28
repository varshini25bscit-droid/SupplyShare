/// Domain model representing a preparedness checklist entry.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    this.category = 'General',
    this.isDone = false,
    this.isHighPriority = false,
  });

  final String id;
  final String title;
  final String category;
  final bool isDone;
  final bool isHighPriority;

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? category,
    bool? isDone,
    bool? isHighPriority,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      isHighPriority: isHighPriority ?? this.isHighPriority,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'isDone': isDone,
        'isHighPriority': isHighPriority,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'General').toString(),
      isDone: json['isDone'] == true,
      isHighPriority: json['isHighPriority'] == true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChecklistItem &&
        other.id == id &&
        other.title == title &&
        other.category == category &&
        other.isDone == isDone &&
        other.isHighPriority == isHighPriority;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, category, isDone, isHighPriority);
}
