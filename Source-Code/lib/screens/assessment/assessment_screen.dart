import "package:flutter/material.dart";

import "../../app_routes.dart";
import "../../shared/widgets/empty_state_view.dart";

export "assessment_wizard_screen.dart";
export "pre_submit_review_screen.dart";

class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.assignment_outlined,
      title: "Assessment",
      message: "Run a guided readiness assessment across prevention, readiness, and action pillars.",
      actionLabel: "Open wizard",
      onAction: () => Navigator.of(context).pushNamed(AppRoutes.assessmentWizard),
    );
  }
}
