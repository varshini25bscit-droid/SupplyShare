enum FocusTag { prevention, readiness, action }

enum AnswerValue { yes, partial, no, notApplicable }

enum AssessmentStatus { draft, inProgress, completed }

enum SeverityLevel { critical, high, moderate, ready }

enum ChecklistPriority { critical, high, medium, low }

String enumName(Object e) => e.toString().split('.').last;

T enumFromName<T>(List<T> values, String? name, T fallback) {
  for (final v in values) {
    if (enumName(v as Object) == name) return v;
  }
  return fallback;
}
