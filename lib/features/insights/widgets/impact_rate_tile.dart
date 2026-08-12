import 'package:flutter/material.dart';

import '../../../core/theme/instagram_theme.dart';
import '../../../data/models/insight_data.dart';
import '../../../widgets/ig_icons.dart';

class ImpactRateTile extends StatelessWidget {
  const ImpactRateTile({super.key, required this.rate});

  final ImpactRate rate;

  Widget get _iconWidget {
    const color = IgColors.textPrimary;
    switch (rate.key) {
      case 'skip':
        return const Icon(IgIcons.skip, size: 22, color: color);
      case 'share':
        return const IgAssetIcon(
          IgIconAssets.share,
          size: 22,
          color: color,
          opticalScale: IgAssetIcon.engagementScale,
        );
      case 'like':
        return const IgAssetIcon(
          IgIconAssets.like,
          size: 22,
          color: color,
          opticalScale: IgAssetIcon.engagementScale,
        );
      case 'save':
        return const IgAssetIcon(
          IgIconAssets.save,
          size: 22,
          color: color,
          opticalScale: IgAssetIcon.engagementScale,
        );
      case 'repost':
        return const IgAssetIcon(
          IgIconAssets.repost,
          size: 22,
          color: color,
          opticalScale: IgAssetIcon.engagementScale,
        );
      case 'comment':
        return const IgAssetIcon(
          IgIconAssets.comment,
          size: 22,
          color: color,
          opticalScale: IgAssetIcon.engagementScale,
        );
      default:
        return const Icon(Icons.circle_outlined, size: 22, color: color);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = rate.positive ? IgColors.positive : IgColors.typical;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: IgColors.cardBg,
            ),
            child: Center(child: _iconWidget),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              rate.title,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: IgColors.textPrimary,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${rate.percent.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: IgColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                rate.status,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
