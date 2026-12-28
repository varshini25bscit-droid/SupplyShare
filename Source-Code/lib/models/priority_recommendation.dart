/// Urgency level for a preparedness recommendation.
enum RecommendationPriority {
  high,
  medium,
  low,
}

/// Target destination for acting on a recommendation.
enum RecommendationTarget {
  assessment,
  checklist,
  supplies,
}

/// Actionable priority recommendation derived from readiness state.
class PriorityRecommendation {
  const PriorityRecommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.target,
    required this.category,
  });

  final String id;
  final String title;
  final String description;
  final RecommendationPriority priority;
  final RecommendationTarget target;
  final String category;
}
