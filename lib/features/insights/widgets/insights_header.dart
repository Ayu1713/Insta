import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/instagram_theme.dart';
import '../../../data/models/insight_data.dart';
import '../../../widgets/ig_icons.dart';
import '../../../widgets/media_image.dart';

/// Full-width 16:9 thumbnail (edge-to-edge) + 5 engagement icons.
/// Cover-crops the reel frame so letterboxed/empty bottom padding is clipped.
class InsightsHeader extends StatelessWidget {
  const InsightsHeader({super.key, required this.data});

  final InsightData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: MediaImage(
                path: data.thumbnailPath,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        EngagementIconRow(data: data),
        const SizedBox(height: 20),
      ],
    );
  }
}

class EngagementIconRow extends StatelessWidget {
  const EngagementIconRow({super.key, required this.data});

  final InsightData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Client spreads icons farther toward the edges (~13% side margins).
      padding: const EdgeInsets.symmetric(horizontal: 44),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Item.asset(asset: IgIconAssets.like, value: data.likes),
          _Item.asset(asset: IgIconAssets.comment, value: data.comments),
          _Item.asset(asset: IgIconAssets.repost, value: data.reposts),
          _Item.asset(asset: IgIconAssets.share, value: data.shares),
          _Item.asset(asset: IgIconAssets.save, value: data.saves),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item.asset({required this.asset, required this.value});

  final String asset;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IgAssetIcon(
          asset,
          size: 36,
          color: IgColors.textPrimary,
          opticalScale: IgAssetIcon.engagementScale,
        ),
        const SizedBox(height: 6),
        Text(
          IgFormat.compactNumber(value),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: IgColors.textPrimary,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
