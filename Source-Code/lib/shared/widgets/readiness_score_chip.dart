import "package:flutter/material.dart";
import "../../core/theme/app_tokens.dart";
import "../../core/theme/app_theme.dart";
import "../../domain/models/enums.dart";

class ReadinessScoreChip extends StatelessWidget {
  final int percent;
  final SeverityLevel band;
  const ReadinessScoreChip({super.key, required this.percent, required this.band});

  @override
  Widget build(BuildContext context) {
    final c = context.readiness;
    final iconAndLabel = _iconAndLabel(band);
    final (Color bg, Color fg) = switch (band) {
      SeverityLevel.critical => (c.criticalContainer, c.critical),
      SeverityLevel.high => (c.highContainer, c.high),
      SeverityLevel.moderate => (c.moderateContainer, c.moderate),
      SeverityLevel.ready => (c.readyContainer, c.ready),
    };
    return Semantics(
      label: "${iconAndLabel.$2} readiness, $percent percent",
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.radiusXl)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconAndLabel.$1, size: 18, color: fg),
            const SizedBox(width: AppTokens.space8),
            Text("$percent%", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: fg, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  (IconData, String) _iconAndLabel(SeverityLevel band) {
    switch (band) {
      case SeverityLevel.critical:
        return (Icons.error_outline, "Critical");
      case SeverityLevel.high:
        return (Icons.priority_high, "Developing");
      case SeverityLevel.moderate:
        return (Icons.trending_up, "Prepared");
      case SeverityLevel.ready:
        return (Icons.verified_outlined, "Strong");
    }
  }
}
