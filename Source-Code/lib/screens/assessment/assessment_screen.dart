import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/responsive_container.dart';

/// Interactive 5-question preparedness assessment that computes a readiness
/// score (0–100) and returns it to the home dashboard when saved.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    this.initialAnswers,
  });

  final List<bool>? initialAnswers;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  static const _questions = <_AssessmentQuestion>[
    _AssessmentQuestion(
      category: 'Water',
      icon: Icons.water_drop_rounded,
      title: 'Clean drinking water reserve',
      subtitle: 'At least 3 days of sealed, safe water is stored.',
    ),
    _AssessmentQuestion(
      category: 'Health',
      icon: Icons.medical_services_rounded,
      title: 'First-aid supplies ready',
      subtitle: 'Bandages, antiseptics, and essentials are unexpired.',
    ),
    _AssessmentQuestion(
      category: 'Safety',
      icon: Icons.flashlight_on_rounded,
      title: 'Lighting & backup power',
      subtitle: 'Working flashlight, batteries, or charged power bank ready.',
    ),
    _AssessmentQuestion(
      category: 'Food',
      icon: Icons.inventory_2_rounded,
      title: 'Non-perishable food staples',
      subtitle: 'Dry or canned food items checked within the last month.',
    ),
    _AssessmentQuestion(
      category: 'Sharing',
      icon: Icons.handshake_rounded,
      title: 'Sharing & contact plan',
      subtitle: 'Emergency contacts saved and surplus items clearly labeled.',
    ),
  ];

  late final List<bool> _answers;

  @override
  void initState() {
    super.initState();
    _answers = widget.initialAnswers != null &&
            widget.initialAnswers!.length == _questions.length
        ? List<bool>.from(widget.initialAnswers!)
        : List<bool>.filled(_questions.length, false);
  }

  int get _checkedCount => _answers.where((value) => value).length;

  int get _scorePercent => ((_checkedCount / _questions.length) * 100).round();

  String get _statusLabel {
    if (_scorePercent >= 80) return AppStrings.readinessStrong;
    if (_scorePercent >= 40) return AppStrings.readinessProgressing;
    return AppStrings.readinessNeedsWork;
  }

  Color _statusColor(ColorScheme colorScheme) {
    if (_scorePercent >= 80) return AppColors.success;
    if (_scorePercent >= 40) return colorScheme.secondary;
    return AppColors.warning;
  }

  void _save() {
    Navigator.of(context).pop<AssessmentResult>(
      AssessmentResult(
        scorePercent: _scorePercent,
        answers: List<bool>.unmodifiable(_answers),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = _statusColor(colorScheme);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.assessmentTitle),
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Live score card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$_scorePercent% Ready',
                              style: theme.textTheme.headlineMedium,
                            ),
                          ),
                          Chip(
                            label: Text(_statusLabel),
                            backgroundColor: statusColor.withValues(alpha: 0.14),
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceSm),
                      Text(
                        '$_checkedCount of ${_questions.length} preparedness checks completed.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                        child: LinearProgressIndicator(
                          value: _scorePercent / 100,
                          minHeight: 10,
                          backgroundColor: colorScheme.primaryContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceXl),
              Text(
                AppStrings.assessmentSubtitle,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spaceMd),
              for (var i = 0; i < _questions.length; i++) ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    value: _answers[i],
                    onChanged: (value) {
                      setState(() => _answers[i] = value ?? false);
                    },
                    secondary: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMd,
                        ),
                      ),
                      child: Icon(
                        _questions[i].icon,
                        color: colorScheme.secondary,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _questions[i].title,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceXs),
                        Text(
                          _questions[i].category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      _questions[i].subtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                    controlAffinity: ListTileControlAffinity.trailing,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spaceLg,
                      vertical: AppConstants.spaceSm,
                    ),
                  ),
                ),
                if (i < _questions.length - 1)
                  const SizedBox(height: AppConstants.spaceMd),
              ],
              const SizedBox(height: AppConstants.spaceXxl),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text(AppStrings.saveAssessment),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Value returned from [AssessmentScreen] when the user saves results.
class AssessmentResult {
  const AssessmentResult({
    required this.scorePercent,
    required this.answers,
  });

  final int scorePercent;
  final List<bool> answers;
}

class _AssessmentQuestion {
  const _AssessmentQuestion({
    required this.category,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String category;
  final IconData icon;
  final String title;
  final String subtitle;
}
