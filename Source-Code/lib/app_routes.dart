import "package:flutter/material.dart";

class AppRoutes {
  static const home = "/";
  static const assessmentWizard = "/assessment/wizard";
  static const preSubmitReview = "/assessment/review";
  static const resultsReport = "/results/report";
  static const guideDetail = "/guides/detail";
  static const snapshotDetail = "/history/snapshot";
  static const settings = "/settings";
}

class AssessmentWizardArgs {
  final String? sessionId;
  final int? initialIndex;
  const AssessmentWizardArgs({this.sessionId, this.initialIndex});
}

class PreSubmitReviewArgs {
  final String sessionId;
  const PreSubmitReviewArgs({required this.sessionId});
}

class ResultsReportArgs {
  final String sessionId;
  const ResultsReportArgs({required this.sessionId});
}

class GuideDetailArgs {
  final String guideId;
  const GuideDetailArgs({required this.guideId});
}

class SnapshotDetailArgs {
  final String sessionId;
  const SnapshotDetailArgs({required this.sessionId});
}
