import "package:flutter/material.dart";

import "../../domain/models/models.dart";


class AppSemantics {
  static String checklistItem(ChecklistItem item) {
    final state = item.isCompleted ? "Completed" : "Open";
    return "$state. ${_priority(item.priority)} priority. ${item.title}. ${item.category}. Due ${item.timeframe}.";
  }

  static String priority(SeverityLevel level) {
    switch (level) {
      case SeverityLevel.critical:
        return "Critical";
      case SeverityLevel.high:
        return "High";
      case SeverityLevel.moderate:
        return "Medium";
      case SeverityLevel.ready:
        return "Low";
    }
  }

  static String _priority(ChecklistPriority priority) {
    switch (priority) {
      case ChecklistPriority.critical:
        return "Critical";
      case ChecklistPriority.high:
        return "High";
      case ChecklistPriority.medium:
        return "Medium";
      case ChecklistPriority.low:
        return "Low";
    }
  }
}
