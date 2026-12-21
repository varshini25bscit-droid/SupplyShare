import 'enums.dart';

class QuestionResponse {
  final String questionId;
  final AnswerValue value;
  final String note;
  final DateTime updatedAt;

  const QuestionResponse({
    required this.questionId,
    required this.value,
    required this.note,
    required this.updatedAt,
  });

  QuestionResponse copyWith({
    String? questionId,
    AnswerValue? value,
    String? note,
    DateTime? updatedAt,
  }) {
    return QuestionResponse(
      questionId: questionId ?? this.questionId,
      value: value ?? this.value,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'value': enumName(value),
        'note': note,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory QuestionResponse.fromJson(Map<String, dynamic> json) {
    return QuestionResponse(
      questionId: json['questionId'] as String? ?? '',
      value: enumFromName(AnswerValue.values, json['value'] as String?, AnswerValue.no),
      note: json['note'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
