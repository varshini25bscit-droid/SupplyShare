import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../data/repositories/checklist_repository.dart';
import '../../data/repositories/supply_repository.dart';
import '../../data/storage/local_storage.dart';
import '../../models/priority_recommendation.dart';
import '../../services/assessment_service.dart';
import '../../services/checklist_service.dart';
import '../../services/privacy_service.dart';
import '../../services/recommendation_service.dart';
import '../../services/share_log_service.dart';
import '../../services/supply_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_info_card.dart';
import '../../widgets/common/error_banner.dart';
import '../../widgets/common/responsive_container.dart';
import '../../widgets/common/supply_share_logo.dart';
import '../assessment/assessment_history_screen.dart';
import '../assessment/assessment_screen.dart';
import '../checklist/checklist_screen.dart';
import '../privacy/privacy_security_screen.dart';
import '../recommendations/recommendations_screen.dart';
import '../supplies/share_log_screen.dart';
import '../supplies/supplies_screen.dart';
import '../tips/tips_screen.dart';

/// Modern, responsive home dashboard for supplyshare with live readiness
/// information, an interactive saved checklist, and functional navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.storage,
  });

  final LocalStorage? storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final LocalStorage _storage;
  late final ChecklistService _checklistService;
  late final SupplyService _supplyService;
  late final AssessmentService _assessmentService;
  late final PrivacyService _privacyService;
  late final ShareLogService _shareLogService;
  final RecommendationService _recommendationService =
      const RecommendationService();

  int? _assessmentScore;
  List<bool>? _assessmentAnswers;
  String? _storageError;

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? FileLocalStorage();
    _checklistService = ChecklistService(
      repository: PersistentChecklistRepository(storage: _storage),
    );
    _supplyService = SupplyService(
      repository: PersistentSupplyRepository(storage: _storage),
    );
    _assessmentService = AssessmentService(storage: _storage);
    _privacyService = PrivacyService(storage: _storage);
    _shareLogService = ShareLogService(storage: _storage);
    _loadOfflineState();
  }

  Future<void> _loadOfflineState() async {
    try {
      await Future.wait([
        _checklistService.load(),
        _supplyService.load(),
        _assessmentService.load(),
        _privacyService.load(),
        _shareLogService.load(),
      ]);
      if (!mounted) return;
      final latest = _assessmentService.latest;
      setState(() {
        _storageError = null;
        if (latest != null) {
          _assessmentScore = latest.scorePercent;
          _assessmentAnswers = latest.answers;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _storageError =
            'Could not load saved offline data. Using in-memory session.';
      });
    }
  }

  Future<void> _persistSafely(Future<void> Function() action) async {
    try {
      await action();
      if (mounted && _storageError != null) {
        setState(() => _storageError = null);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _storageError =
            'Unable to save changes to local storage. Retry when ready.';
      });
    }
  }

  int get _readinessPercent {
    if (_assessmentScore != null) return _assessmentScore!;
    return (_checklistService.completionRatio * 100).round();
  }

  String get _readinessStatus {
    final score = _readinessPercent;
    if (score >= 80) return AppStrings.readinessStrong;
    if (score >= 40) return AppStrings.readinessProgressing;
    return AppStrings.readinessNeedsWork;
  }

  Color _readinessColor(ColorScheme colorScheme) {
    final score = _readinessPercent;
    if (score >= 80) return AppColors.success;
    if (score >= 40) return colorScheme.secondary;
    return AppColors.warning;
  }

  Future<void> _openAssessment() async {
    final result = await Navigator.of(context).push<AssessmentResult>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(initialAnswers: _assessmentAnswers),
      ),
    );
    if (!mounted || result == null) return;
    await _persistSafely(
      () => _assessmentService.recordAssessment(answers: result.answers),
    );
    if (!mounted) return;
    setState(() {
      _assessmentScore = result.scorePercent;
      _assessmentAnswers = result.answers;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${AppStrings.assessmentSaved} (${result.scorePercent}%)',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openAssessmentHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            AssessmentHistoryScreen(assessmentService: _assessmentService),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openChecklist() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ChecklistScreen(checklistService: _checklistService),
      ),
    );
    await _persistSafely(_checklistService.save);
    if (mounted) setState(() {});
  }

  Future<void> _openSupplies() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SuppliesScreen(
          supplyService: _supplyService,
          shareLogService: _shareLogService,
        ),
      ),
    );
    await _persistSafely(_supplyService.save);
    if (mounted) setState(() {});
  }

  Future<void> _openShareLog() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ShareLogScreen(shareLogService: _shareLogService),
      ),
    );
    if (mounted) setState(() {});
  }

  void _openTips() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const TipsScreen()),
    );
  }

  Future<void> _openPrivacySecurity() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PrivacySecurityScreen(
          privacyService: _privacyService,
          onDataCleared: () async {
            await _assessmentService.clearHistory();
            _checklistService.resetToDefaults();
            _supplyService.clearAll();
            if (mounted) {
              setState(() {
                _assessmentScore = null;
                _assessmentAnswers = null;
              });
            }
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _handleRecommendationTarget(RecommendationTarget target) {
    switch (target) {
      case RecommendationTarget.assessment:
        _openAssessment();
      case RecommendationTarget.checklist:
        _openChecklist();
      case RecommendationTarget.supplies:
        _openSupplies();
    }
  }

  void _openRecommendations(List<PriorityRecommendation> recs) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecommendationsScreen(
          recommendations: recs,
          onAction: _handleRecommendationTarget,
        ),
      ),
    );
  }

  Future<void> _showQuickAddChecklistDialog() async {
    final controller = TextEditingController();
    String? errorText;

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(AppStrings.addItem),
              content: TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Checklist item',
                  hintText: 'e.g. Spare batteries',
                  errorText: errorText,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (controller.text.trim().isEmpty) {
                      setDialogState(() {
                        errorText = 'Please enter an item name.';
                      });
                      return;
                    }
                    _checklistService.addItem(
                      controller.text,
                      category: 'Essentials',
                    );
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    if (added == true && mounted) {
      await _persistSafely(_checklistService.save);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final checklistItems = _checklistService.listItems();
    final previewItems = checklistItems.take(4).toList(growable: false);
    final recommendations = _recommendationService.generate(
      latestAssessment: _assessmentService.latest,
      checklistItems: checklistItems,
      supplies: _supplyService.listItems(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SupplyShareLogo(size: 32, onDarkBackground: true),
            SizedBox(width: AppConstants.spaceMd),
            Flexible(
              child: Text(
                AppConstants.appName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Assessment History',
            icon: const Icon(Icons.history_rounded),
            onPressed: _openAssessmentHistory,
          ),
          IconButton(
            tooltip: AppStrings.startAssessment,
            icon: const Icon(Icons.fact_check_rounded),
            onPressed: _openAssessment,
          ),
          IconButton(
            tooltip: 'Privacy & Security',
            icon: const Icon(Icons.shield_outlined),
            onPressed: _openPrivacySecurity,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_storageError != null) ...[
                ErrorBanner(
                  message: _storageError!,
                  onRetry: _loadOfflineState,
                  onDismiss: () => setState(() => _storageError = null),
                ),
                const SizedBox(height: AppConstants.spaceMd),
              ],
              // 1. Welcome banner + primary Preparedness Assessment button
              _WelcomeBanner(
                isDark: theme.brightness == Brightness.dark,
                onStartAssessment: _openAssessment,
              ),
              const SizedBox(height: AppConstants.spaceXxl),

              // 2. Readiness information card
              _ReadinessCard(
                scorePercent: _readinessPercent,
                statusLabel: _readinessStatus,
                statusColor: _readinessColor(colorScheme),
                completedChecklist: _checklistService.completedCount,
                totalChecklist: _checklistService.totalCount,
                supplyCount: _supplyService.listItems().length,
                hasSavedAssessment: _assessmentScore != null,
                onUpdateAssessment: _openAssessment,
              ),
              if (recommendations.isNotEmpty) ...[
                const SizedBox(height: AppConstants.spaceLg),
                _TopRecommendationBanner(
                  recommendation: recommendations.first,
                  totalCount: recommendations.length,
                  onViewAll: () => _openRecommendations(recommendations),
                  onAct: () =>
                      _handleRecommendationTarget(recommendations.first.target),
                ),
              ],
              const SizedBox(height: AppConstants.spaceXxl),

              // 3. Saved checklist section
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceXs,
                children: [
                  Text(
                    AppStrings.checklistHeading,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: _showQuickAddChecklistDialog,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                      TextButton(
                        onPressed: _openChecklist,
                        child: const Text(AppStrings.viewAll),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              if (previewItems.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spaceLg),
                    child: Text(
                      AppStrings.emptyChecklistMessage,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                for (var i = 0; i < previewItems.length; i++) ...[
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: CheckboxListTile(
                      value: previewItems[i].isDone,
                      onChanged: (_) async {
                        setState(() {
                          _checklistService.toggleItem(previewItems[i].id);
                        });
                        await _persistSafely(_checklistService.save);
                      },
                      title: Text(
                        previewItems[i].title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          decoration: previewItems[i].isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        previewItems[i].category,
                        style: theme.textTheme.bodySmall,
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceMd,
                        vertical: 2,
                      ),
                    ),
                  ),
                  if (i < previewItems.length - 1)
                    const SizedBox(height: AppConstants.spaceSm),
                ],
              const SizedBox(height: AppConstants.spaceXxl),

              // 4. Functional navigation cards
              Text(
                AppStrings.navigationHeading,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppConstants.spaceMd),
              _NavigationCardGrid(
                items: [
                  _NavCardData(
                    icon: Icons.fact_check_rounded,
                    title: AppStrings.navAssessmentTitle,
                    description: AppStrings.navAssessmentDesc,
                    onTap: _openAssessment,
                  ),
                  _NavCardData(
                    icon: Icons.inventory_rounded,
                    title: AppStrings.navSuppliesTitle,
                    description: AppStrings.navSuppliesDesc,
                    onTap: _openSupplies,
                  ),
                  _NavCardData(
                    icon: Icons.checklist_rounded,
                    title: AppStrings.navChecklistTitle,
                    description: AppStrings.navChecklistDesc,
                    onTap: _openChecklist,
                  ),
                  _NavCardData(
                    icon: Icons.lightbulb_rounded,
                    title: AppStrings.navTipsTitle,
                    description: AppStrings.navTipsDesc,
                    onTap: _openTips,
                  ),
                  _NavCardData(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Share Log',
                    description:
                        'Record and review responsible supply handoffs.',
                    onTap: _openShareLog,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.isDark,
    required this.onStartAssessment,
  });

  final bool isDark;
  final VoidCallback onStartAssessment;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.heroGradientDark : AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: isDark ? 0.35 : 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact =
              constraints.maxWidth < AppConstants.compactBreakpoint;
          final padding =
              isCompact ? AppConstants.spaceXl : AppConstants.spaceXxl;

          return Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceMd,
                    vertical: AppConstants.spaceXs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.waving_hand_rounded,
                        size: 14,
                        color: AppColors.skyBlue,
                      ),
                      const SizedBox(width: AppConstants.spaceXs + 2),
                      Text(
                        AppStrings.readyBadge,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                Text(
                  AppStrings.heroTitle,
                  style: (isCompact
                          ? textTheme.headlineMedium
                          : textTheme.displaySmall)
                      ?.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                Text(
                  AppStrings.heroSubtitle,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.iceBlue,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXl),
                SizedBox(
                  width: isCompact ? double.infinity : null,
                  child: FilledButton.icon(
                    onPressed: onStartAssessment,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.lightBlue,
                      foregroundColor: AppColors.white,
                    ),
                    icon: const Icon(Icons.fact_check_rounded),
                    label: const Text(
                      AppStrings.startAssessment,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({
    required this.scorePercent,
    required this.statusLabel,
    required this.statusColor,
    required this.completedChecklist,
    required this.totalChecklist,
    required this.supplyCount,
    required this.hasSavedAssessment,
    required this.onUpdateAssessment,
  });

  final int scorePercent;
  final String statusLabel;
  final Color statusColor;
  final int completedChecklist;
  final int totalChecklist;
  final int supplyCount;
  final bool hasSavedAssessment;
  final VoidCallback onUpdateAssessment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceXl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppConstants.spaceSm,
              runSpacing: AppConstants.spaceXs,
              children: [
                Text(
                  AppStrings.readinessHeading,
                  style: theme.textTheme.titleLarge,
                ),
                Chip(
                  label: Text(statusLabel),
                  backgroundColor: statusColor.withValues(alpha: 0.14),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: statusColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Semantics(
              label:
                  'Readiness score $scorePercent percent, status $statusLabel',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$scorePercent%',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        hasSavedAssessment
                            ? 'Saved assessment score'
                            : AppStrings.readinessDefaultHint,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusPill),
              child: Semantics(
                label: 'Readiness progress $scorePercent percent',
                child: LinearProgressIndicator(
                  value: scorePercent / 100,
                  minHeight: 10,
                  backgroundColor: colorScheme.primaryContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),
            Wrap(
              spacing: AppConstants.spaceSm,
              runSpacing: AppConstants.spaceSm,
              children: [
                _StatPill(
                  icon: Icons.checklist_rounded,
                  label: '$completedChecklist/$totalChecklist checked',
                ),
                _StatPill(
                  icon: Icons.inventory_2_rounded,
                  label: '$supplyCount supplies listed',
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceLg),
            OutlinedButton.icon(
              onPressed: onUpdateAssessment,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                hasSavedAssessment
                    ? AppStrings.retakeAssessment
                    : AppStrings.startAssessment,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spaceMd,
        vertical: AppConstants.spaceSm - 2,
      ),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.secondary),
          const SizedBox(width: AppConstants.spaceXs + 2),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationCardGrid extends StatelessWidget {
  const _NavigationCardGrid({required this.items});

  final List<_NavCardData> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= AppConstants.compactBreakpoint ? 2 : 1;
        const spacing = AppConstants.spaceMd;

        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                AppInfoCard(
                  icon: items[i].icon,
                  title: items[i].title,
                  description: items[i].description,
                  onTap: items[i].onTap,
                  trailing: Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: colorScheme.secondary,
                  ),
                ),
                if (i < items.length - 1) const SizedBox(height: spacing),
              ],
            ],
          );
        }

        final itemWidth = (width - spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: itemWidth,
                child: AppInfoCard(
                  icon: item.icon,
                  title: item.title,
                  description: item.description,
                  onTap: item.onTap,
                  trailing: Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: colorScheme.secondary,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NavCardData {
  const _NavCardData({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
}

class _TopRecommendationBanner extends StatelessWidget {
  const _TopRecommendationBanner({
    required this.recommendation,
    required this.totalCount,
    required this.onViewAll,
    required this.onAct,
  });

  final PriorityRecommendation recommendation;
  final int totalCount;
  final VoidCallback onViewAll;
  final VoidCallback onAct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppConstants.spaceSm,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.priority_high_rounded,
                      size: 18,
                      color: colorScheme.secondary,
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    Text(
                      'Top Priority ($totalCount)',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: onViewAll,
                  child: const Text(AppStrings.viewAll),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceXs),
            Text(
              recommendation.title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppConstants.spaceXs),
            Text(
              recommendation.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onAct,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Take Action'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
