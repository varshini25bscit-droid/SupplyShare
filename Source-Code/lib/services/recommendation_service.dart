import '../models/assessment_record.dart';
import '../models/checklist_item.dart';
import '../models/priority_recommendation.dart';
import '../models/supply_item.dart';

/// Generates prioritized preparedness recommendations from current
/// assessment, checklist, and supply state.
class RecommendationService {
  const RecommendationService();

  List<PriorityRecommendation> generate({
    required AssessmentRecord? latestAssessment,
    required List<ChecklistItem> checklistItems,
    required List<SupplyItem> supplies,
  }) {
    final recommendations = <PriorityRecommendation>[];

    if (latestAssessment == null) {
      recommendations.add(
        const PriorityRecommendation(
          id: 'rec-initial-assessment',
          title: 'Complete your initial assessment',
          description:
              'Run the 5-point preparedness check to establish your baseline score.',
          priority: RecommendationPriority.high,
          target: RecommendationTarget.assessment,
          category: 'Assessment',
        ),
      );
    } else {
      for (final entry in latestAssessment.categoryScores.entries) {
        if (entry.value < 100) {
          recommendations.add(
            PriorityRecommendation(
              id: 'rec-gap-${entry.key.toLowerCase()}',
              title: 'Strengthen ${entry.key} readiness',
              description:
                  'Your last assessment flagged ${entry.key} as incomplete. Review and restock this area.',
              priority: entry.key == 'Water' || entry.key == 'Health'
                  ? RecommendationPriority.high
                  : RecommendationPriority.medium,
              target: RecommendationTarget.assessment,
              category: entry.key,
            ),
          );
        }
      }
    }

    final pendingChecklist = checklistItems.where((item) => !item.isDone).toList();
    if (pendingChecklist.isNotEmpty) {
      final first = pendingChecklist.first;
      recommendations.add(
        PriorityRecommendation(
          id: 'rec-checklist-pending',
          title: 'Finish ${pendingChecklist.length} pending checklist item(s)',
          description: 'Next up: "${first.title}" (${first.category}).',
          priority: pendingChecklist.length >= 3
              ? RecommendationPriority.high
              : RecommendationPriority.medium,
          target: RecommendationTarget.checklist,
          category: 'Checklist',
        ),
      );
    }

    final lowStock = supplies.where((item) => item.quantity <= 2).toList();
    if (supplies.isEmpty) {
      recommendations.add(
        const PriorityRecommendation(
          id: 'rec-supplies-empty',
          title: 'List your first shared supply',
          description:
              'Add surplus essentials so neighbors or teammates can see what is available.',
          priority: RecommendationPriority.low,
          target: RecommendationTarget.supplies,
          category: 'Supplies',
        ),
      );
    } else if (lowStock.isNotEmpty) {
      final names = lowStock.take(2).map((s) => s.name).join(', ');
      recommendations.add(
        PriorityRecommendation(
          id: 'rec-supplies-low',
          title: 'Restock low-quantity supplies (${lowStock.length})',
          description: 'Low stock detected for: $names.',
          priority: RecommendationPriority.medium,
          target: RecommendationTarget.supplies,
          category: 'Supplies',
        ),
      );
    }

    recommendations.sort((a, b) => a.priority.index.compareTo(b.priority.index));
    return List<PriorityRecommendation>.unmodifiable(recommendations);
  }
}
