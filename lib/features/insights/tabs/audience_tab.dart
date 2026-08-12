import 'package:flutter/material.dart';

import '../../../core/theme/instagram_theme.dart';
import '../../../data/models/insight_data.dart';
import '../widgets/common_widgets.dart';

class AudienceTab extends StatefulWidget {
  const AudienceTab({super.key, required this.data});

  final InsightData data;

  @override
  State<AudienceTab> createState() => _AudienceTabState();
}

class _AudienceTabState extends State<AudienceTab> {
  String _detail = 'Age';

  List<LabeledPercent> get _detailList {
    switch (_detail) {
      case 'Country':
        return widget.data.countryBreakdown;
      case 'Gender':
        return widget.data.genderBreakdown;
      default:
        return widget.data.ageBreakdown;
    }
  }

  Color _barColor(LabeledPercent item) {
    if (_detail == 'Gender') {
      return item.label.toLowerCase().contains('women') ||
              item.label.toLowerCase().contains('female')
          ? IgColors.blue
          : IgColors.magenta;
    }
    return IgColors.magenta;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        const SectionHeader(
          title: 'Who viewed your reel',
          infoText: 'Breakdown of viewers by follower status.',
        ),
        StackedPercentBar(
          label: 'Followers',
          percent: data.followersPercent,
          color: IgColors.magenta,
        ),
        StackedPercentBar(
          label: 'Non-followers',
          percent: data.nonFollowersPercent,
          color: IgColors.blue,
        ),
        const SectionHeader(
          title: 'Audience details',
          infoText: 'Demographics of people who viewed your reel.',
        ),
        FilterPills(
          options: const ['Age', 'Country', 'Gender'],
          selected: _detail,
          onSelected: (v) => setState(() => _detail = v),
          style: FilterPillStyle.soft,
        ),
        const SizedBox(height: 8),
        // Same stacked (label above, full-width bar below) format as
        // Followers/Non-followers above and Top sources of views, so Age,
        // Country, and Gender all look identical (client feedback).
        ..._detailList.map(
          (item) => StackedPercentBar(
            label: item.label,
            percent: item.percent,
            color: _barColor(item),
          ),
        ),
      ],
    );
  }
}
