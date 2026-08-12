import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../data/models/insight_data.dart';
import '../../../widgets/ig_icons.dart';
import '../../../widgets/media_image.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class EngagementTab extends StatelessWidget {
  const EngagementTab({super.key, required this.data});

  final InsightData data;

  @override
  Widget build(BuildContext context) {
    final likesMax = data.likesTimingCurve.isEmpty
        ? 20.0
        : data.likesTimingCurve.reduce((a, b) => a > b ? a : b);
    final chartMax = likesMax <= 10
        ? 10.0
        : likesMax <= 20
            ? 20.0
            : ((likesMax / 10).ceil() * 10).toDouble();

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        const SectionHeader(
          title: 'Actions after viewing',
          infoText: 'Actions people took after watching your reel.',
        ),
        MetricListRow(
          label: 'Profile visits',
          value: IgFormat.compactNumber(data.profileVisits),
        ),
        MetricListRow(
          label: 'Follows',
          value: IgFormat.compactNumber(data.follows),
        ),
        const SectionHeader(
          title: 'Interactions',
          infoText: 'How people interacted with your reel.',
        ),
        MetricListRow(label: 'Likes', value: IgFormat.compactNumber(data.likes)),
        MetricListRow(
          label: 'Comments',
          value: IgFormat.compactNumber(data.comments),
        ),
        MetricListRow(
          label: 'Reposts',
          value: IgFormat.compactNumber(data.reposts),
        ),
        MetricListRow(
          label: 'Shares',
          value: IgFormat.compactNumber(data.shares),
        ),
        MetricListRow(label: 'Saves', value: IgFormat.compactNumber(data.saves)),
        const SectionHeader(
          title: 'When people liked your reel',
          infoText: 'When likes happened during your reel.',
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
                    child: Icon(
                      IgIcons.play,
                      color: Colors.white70,
                      size: 36,
                    ),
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
            curve: data.likesTimingCurve,
            durationSeconds: data.durationSeconds,
            maxY: chartMax,
          ),
        ),
      ],
    );
  }
}
