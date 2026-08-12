import 'package:flutter/material.dart';

/// Paths for client-provided icons under [assets/icons/].
class IgIconAssets {
  IgIconAssets._();

  static const camera = 'assets/icons/camera.png';
  static const comment = 'assets/icons/comment.png';
  static const repost = 'assets/icons/repost.png';
  static const share = 'assets/icons/share.png';
  static const save = 'assets/icons/save.png';
  static const menuLines = 'assets/icons/menu_lines.png';
  static const eye = 'assets/icons/eye.png';
  static const boost = 'assets/icons/boost.png';
  static const edits = 'assets/icons/edits.png';
  static const like = 'assets/icons/like.png';
}

/// Tinted asset icon (white source PNGs → any [color]).
///
/// [opticalScale] enlarges the glyph inside a fixed [size] box — useful when
/// source PNGs include extra transparent padding so they look undersized.
class IgAssetIcon extends StatelessWidget {
  const IgAssetIcon(
    this.asset, {
    super.key,
    this.size = 28,
    this.color = Colors.white,
    this.opticalScale = 1.0,
  });

  final String asset;
  final double size;
  final Color color;
  final double opticalScale;

  /// Padding compensation for client engagement PNGs (like/comment/…).
  static const double engagementScale = 1.45;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      width: size,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
    if (opticalScale == 1.0) return image;
    return SizedBox(
      width: size,
      height: size,
      child: Transform.scale(scale: opticalScale, child: image),
    );
  }
}

/// Fallback Material icons where no client PNG was provided.
class IgIcons {
  IgIcons._();

  static const IconData like = Icons.favorite_border;
  static const IconData insightsChart = Icons.show_chart;
  static const IconData skip = Icons.history_toggle_off;
  static const IconData play = Icons.play_circle_fill;
}
