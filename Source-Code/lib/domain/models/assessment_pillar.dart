import 'enums.dart';

class AssessmentPillar {
  final String id;
  final String title;
  final String description;
  final FocusTag focusTag;
  final double weight;
  final String iconKey;

  const AssessmentPillar({
    required this.id,
    required this.title,
    required this.description,
    required this.focusTag,
    required this.weight,
    required this.iconKey,
  });

  AssessmentPillar copyWith({
    String? id,
    String? title,
    String? description,
    FocusTag? focusTag,
    double? weight,
    String? iconKey,
  }) {
    return AssessmentPillar(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      focusTag: focusTag ?? this.focusTag,
      weight: weight ?? this.weight,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'focusTag': enumName(focusTag),
        'weight': weight,
        'iconKey': iconKey,
      };

  factory AssessmentPillar.fromJson(Map<String, dynamic> json) {
    return AssessmentPillar(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      focusTag: enumFromName(FocusTag.values, json['focusTag'] as String?, FocusTag.readiness),
      weight: (json['weight'] as num?)?.toDouble() ?? 1.0,
      iconKey: json['iconKey'] as String? ?? 'category',
    );
  }
}
