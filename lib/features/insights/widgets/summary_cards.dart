import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/instagram_theme.dart';
import '../../../data/models/insight_data.dart';

class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key, required this.data});

  final InsightData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Card(
                  label: 'Views',
                  value: IgFormat.plainNumber(data.views),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Card(
                  label: 'Viewers',
                  value: IgFormat.plainNumber(data.viewers),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Card(
                  label: 'Average watch',
                  value: IgFormat.seconds(data.averageWatchSeconds),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Card(
                  label: 'Follows',
                  value: IgFormat.plainNumber(data.follows),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: IgColors.cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w500,
              color: IgColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: IgColors.textPrimary,
              letterSpacing: -0.3,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
