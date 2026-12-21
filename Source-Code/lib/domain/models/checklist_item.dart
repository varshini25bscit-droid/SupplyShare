import 'enums.dart';

class ChecklistItem {
  final String id;
  final String sourceSessionId;
  final String sourceQuestionId;
  final String title;
  final String category;
  final ChecklistPriority priority;
  final String timeframe;
  final String notes;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;

  const ChecklistItem({
    required this.id,
    required this.sourceSessionId,
    required this.sourceQuestionId,
    required this.title,
    required this.category,
    required this.priority,
    required this.timeframe,
    required this.notes,
    required this.isCompleted,
    required this.createdAt,
    required this.completedAt,
  });

  ChecklistItem copyWith({
    String? id,
    String? sourceSessionId,
    String? sourceQuestionId,
    String? title,
    String? category,
    ChecklistPriority? priority,
    String? timeframe,
    String? notes,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      sourceSessionId: sourceSessionId ?? this.sourceSessionId,
      sourceQuestionId: sourceQuestionId ?? this.sourceQuestionId,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      timeframe: timeframe ?? this.timeframe,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sourceSessionId': sourceSessionId,
        'sourceQuestionId': sourceQuestionId,
        'title': title,
        'category': category,
        'priority': enumName(priority),
        'timeframe': timeframe,
        'notes': notes,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String? ?? '',
      sourceSessionId: json['sourceSessionId'] as String? ?? '',
      sourceQuestionId: json['sourceQuestionId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      priority: enumFromName(ChecklistPriority.values, json['priority'] as String?, ChecklistPriority.medium),
      timeframe: json['timeframe'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      completedAt: json['completedAt'] == null ? null : DateTime.tryParse(json['completedAt'] as String),
    );
  }
}
