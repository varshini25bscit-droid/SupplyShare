import "package:flutter/material.dart";
import "../../core/theme/app_tokens.dart";

enum StatusBannerTone { info, success, warning, danger }

class StatusBanner extends StatelessWidget {
  final String message;
  final String? title;
  final StatusBannerTone tone;
  final IconData? icon;
  const StatusBanner({super.key, required this.message, this.title, this.tone = StatusBannerTone.info, this.icon});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg, IconData ic) = switch (tone) {
      StatusBannerTone.info => (scheme.secondaryContainer, scheme.onSecondaryContainer, Icons.info_outline),
      StatusBannerTone.success => (scheme.tertiaryContainer, scheme.onTertiaryContainer, Icons.check_circle_outline),
      StatusBannerTone.warning => (scheme.errorContainer.withValues(alpha: 0.7), scheme.onErrorContainer, Icons.warning_amber_rounded),
      StatusBannerTone.danger => (scheme.errorContainer, scheme.onErrorContainer, Icons.error_outline),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? ic, color: fg),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w700)),
                if (title != null) const SizedBox(height: AppTokens.space4),
                Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
