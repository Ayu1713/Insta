import 'package:flutter/material.dart';

import '../../../core/theme/instagram_theme.dart';
import '../../../data/models/insight_data.dart';
import '../../../widgets/ig_icons.dart';
import '../../../widgets/media_image.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';
import '../widgets/impact_rate_tile.dart';
import '../widgets/summary_cards.dart';

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key, required this.data});

  final InsightData data;

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  String _filter = 'All';

  ViewsSeries get _series {
    switch (_filter) {
      case 'Followers':
        return widget.data.viewsFollowers;
      case 'Non-followers':
        return widget.data.viewsNonFollowers;
      default:
        return widget.data.viewsAll;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        const SectionHeader(
          title: 'Summary',
          infoText: 'Summary of how your reel is performing.',
        ),
        SummaryCards(data: data),
        const SectionHeader(
          title: 'Views over time',
          infoText:
              'How views accumulated for this reel compared to your typical reel.',
        ),
        FilterPills(
          options: const ['All', 'Followers', 'Non-followers'],
          selected: _filter,
          onSelected: (v) => setState(() => _filter = v),
          style: FilterPillStyle.soft,
        ),
        ViewsOverTimeChart(series: _series),
        const SectionHeader(
          title: 'What impacts your views',
          infoText: 'Rates are listed in order of importance to reach.',
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'Rates are listed in order of importance to reach.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: IgColors.textSecondary,
            ),
          ),
        ),
        ...data.impactRates.map((r) => ImpactRateTile(rate: r)),
        const SectionHeader(
          // Manual break matches Instagram's own wrap point for this title
          // (our narrower system font doesn't naturally wrap here otherwise),
          // so the info icon sits with real space on its own line like the
          // reference, instead of trailing right after "reel".
          title: 'How long people watched your\nreel',
          infoText: 'Audience retention across the length of your reel.',
        ),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 120,
              height: 200,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MediaImage(
                    path: data.thumbnailPath,
                    alignment: Alignment.topCenter,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  const Center(
                    child: Icon(IgIcons.play, color: Colors.white70, size: 36),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: RetentionChart(
            curve: data.retentionCurve,
            durationSeconds: data.durationSeconds,
          ),
        ),
        const SectionHeader(
          title: 'Top sources of views',
          infoText: 'Where people found your reel.',
        ),
        // Client: percentage bar below label (not beside it)
        ...data.viewSources.map(
          (s) => StackedPercentBar(
            label: s.label,
            percent: s.percent,
            color: IgColors.magenta,
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Ad',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: const Icon(
            Icons.trending_up,
            color: IgColors.textPrimary,
            size: 26,
          ),
          title: const Text(
            'Boost this reel',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          trailing: const Icon(Icons.chevron_right, size: 28),
          onTap: () {},
        ),
      ],
    );
  }
}
