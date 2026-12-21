import "package:flutter/material.dart";
import "../../core/constants/app_semantics.dart";
import "../../core/theme/app_tokens.dart";
import "../../core/theme/app_theme.dart";
import "../../domain/models/enums.dart";

class PriorityBadge extends StatelessWidget {
  final SeverityLevel level;
  final bool compact;
  const PriorityBadge({super.key, required this.level, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.readiness;
    final iconAndLabel = _iconAndLabel(level);
    final (Color bg, Color fg) = switch (level) {
      SeverityLevel.critical => (c.criticalContainer, c.critical),
      SeverityLevel.high => (c.highContainer, c.high),
      SeverityLevel.moderate => (c.moderateContainer, c.moderate),
      SeverityLevel.ready => (c.readyContainer, c.ready),
    };
    return Semantics(
      label: "${AppSemantics.priority(level)} priority",
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? AppTokens.space8 : AppTokens.space12, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconAndLabel.$1, size: 14, color: fg),
            const SizedBox(width: AppTokens.space4),
            Text(
              iconAndLabel.$2,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  (IconData, String) _iconAndLabel(SeverityLevel level) {
    switch (level) {
      case SeverityLevel.critical:
        return (Icons.error_outline, "Critical");
      case SeverityLevel.high:
        return (Icons.priority_high, "High");
      case SeverityLevel.moderate:
        return (Icons.remove_circle_outline, "Medium");
      case SeverityLevel.ready:
        return (Icons.check_circle_outline, "Low");
    }
  }
}
