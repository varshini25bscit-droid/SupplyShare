import 'enums.dart';

class ResourceGuide {
  final String id;
  final String title;
  final FocusTag focusTag;
  final String summary;
  final List<String> steps;
  final String safetyNote;
  final List<String> tags;

  const ResourceGuide({
    required this.id,
    required this.title,
    required this.focusTag,
    required this.summary,
    required this.steps,
    required this.safetyNote,
    required this.tags,
  });

  ResourceGuide copyWith({
    String? id,
    String? title,
    FocusTag? focusTag,
    String? summary,
    List<String>? steps,
    String? safetyNote,
    List<String>? tags,
  }) {
    return ResourceGuide(
      id: id ?? this.id,
      title: title ?? this.title,
      focusTag: focusTag ?? this.focusTag,
      summary: summary ?? this.summary,
      steps: steps ?? this.steps,
      safetyNote: safetyNote ?? this.safetyNote,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'focusTag': enumName(focusTag),
        'summary': summary,
        'steps': steps,
        'safetyNote': safetyNote,
        'tags': tags,
      };

  factory ResourceGuide.fromJson(Map<String, dynamic> json) {
    return ResourceGuide(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      focusTag: enumFromName(FocusTag.values, json['focusTag'] as String?, FocusTag.readiness),
      summary: json['summary'] as String? ?? '',
      steps: ((json['steps'] as List?) ?? const []).map((e) => e.toString()).toList(),
      safetyNote: json['safetyNote'] as String? ?? '',
      tags: ((json['tags'] as List?) ?? const []).map((e) => e.toString()).toList(),
    );
  }
}
