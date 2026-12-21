import "package:flutter/material.dart";
import "../core/constants/app_constants.dart";
import "../core/theme/app_tokens.dart";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
        padding: AppTokens.pagePadding,
        children: [
          Text(AppConstants.appName, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppTokens.space8),
          Text(AppConstants.appTagline, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppTokens.space24),
          Card(
            child: Padding(
              padding: AppTokens.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Readiness overview", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppTokens.space8),
                  Text("Start an assessment to see your readiness score, gaps, and next actions.", style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppTokens.space16),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed("/assessment/wizard"),
                    icon: const Icon(Icons.assignment_outlined),
                    label: const Text("Start assessment"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

