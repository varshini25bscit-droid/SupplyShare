import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../widgets/common/app_info_card.dart';
import '../../widgets/common/responsive_container.dart';

/// Filterable guide with practical tips for preparedness and responsible sharing.
class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  String _selectedCategory = 'All';

  static const _categories = ['All', 'Preparedness', 'Sharing', 'Assessment'];

  static const _tips = <_TipData>[
    _TipData(
      category: 'Preparedness',
      icon: Icons.water_drop_rounded,
      title: 'Rotate Water & Dry Food',
      description:
          'Check expiration dates every few months and cycle older items first so reserves stay fresh.',
    ),
    _TipData(
      category: 'Preparedness',
      icon: Icons.medical_services_rounded,
      title: 'Keep Essentials Accessible',
      description:
          'Store first-aid, flashlights, and backup batteries together in one easy-to-find container.',
    ),
    _TipData(
      category: 'Sharing',
      icon: Icons.handshake_rounded,
      title: 'Label Quantities Clearly',
      description:
          'Include exact counts and units when listing shared supplies to prevent confusion.',
    ),
    _TipData(
      category: 'Sharing',
      icon: Icons.verified_rounded,
      title: 'Share Unopened, Safe Items',
      description:
          'Only offer sealed, clean, and unexpired essentials so every handoff stays safe.',
    ),
    _TipData(
      category: 'Assessment',
      icon: Icons.analytics_rounded,
      title: 'Re-check After Every Use',
      description:
          'Update your checklist and retake the quick assessment whenever you share or restock items.',
    ),
  ];

  List<_TipData> get _visibleTips {
    if (_selectedCategory == 'All') return _tips;
    return _tips
        .where((tip) => tip.category == _selectedCategory)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final tips = _visibleTips;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.tipsTitle),
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceSm,
                children: [
                  for (final category in _categories)
                    ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceLg),
              for (var i = 0; i < tips.length; i++) ...[
                AppInfoCard(
                  icon: tips[i].icon,
                  title: tips[i].title,
                  description: tips[i].description,
                  trailing: Chip(label: Text(tips[i].category)),
                ),
                if (i < tips.length - 1)
                  const SizedBox(height: AppConstants.spaceMd),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TipData {
  const _TipData({
    required this.category,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String category;
  final IconData icon;
  final String title;
  final String description;
}
