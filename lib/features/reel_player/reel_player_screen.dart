import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../core/formatters.dart';
import '../../data/models/insight_data.dart';
import '../../state/insight_controller.dart';
import '../../widgets/ig_icons.dart';
import '../../widgets/long_press_detector.dart';
import '../../widgets/media_image.dart';
import '../insights/reel_insights_screen.dart';

const double _kHorizontalPadding = 16;

class ReelPlayerScreen extends StatefulWidget {
  const ReelPlayerScreen({super.key});

  @override
  State<ReelPlayerScreen> createState() => _ReelPlayerScreenState();
}

class _ReelPlayerScreenState extends State<ReelPlayerScreen> {
  VideoPlayerController? _controller;
  String? _loadedPath;
  double _progress = 0;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final c = _controller;
      if (c == null || !c.value.isInitialized || !mounted) return;
      final total = c.value.duration.inMilliseconds;
      if (total <= 0) return;
      final next = (c.value.position.inMilliseconds / total).clamp(0.0, 1.0);
      if ((next - _progress).abs() > 0.002) {
        setState(() => _progress = next);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final path = context.watch<InsightController>().data.videoPath;
    if (path != _loadedPath) {
      _loadedPath = path;
      _initVideo(path);
    }
  }

  Future<void> _initVideo(String path) async {
    final old = _controller;
    _controller = null;
    if (mounted) setState(() => _progress = 0);
    await old?.dispose();

    if (path.trim().isEmpty) {
      if (mounted) setState(() {});
      return;
    }

    final VideoPlayerController controller = path.startsWith('asset:')
        ? VideoPlayerController.asset(path.substring(6))
        : VideoPlayerController.file(File(path));
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() => _controller = null);
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  void _openInsights() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ReelInsightsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<InsightController>().data;
    final c = _controller;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarDividerColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
        // Android draws a translucent grey scrim over the gesture nav area
        // by default; disable it so our black bar reaches true edge-to-edge.
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (c != null && c.value.isInitialized)
              IgnorePointer(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: c.value.size.width,
                    height: c.value.size.height,
                    child: VideoPlayer(c),
                  ),
                ),
              )
            else
              IgnorePointer(
                child: Image.asset(
                  'assets/images/reel_poster.jpg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => MediaImage(
                    path: data.thumbnailPath,
                    alignment: Alignment.topCenter,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Color(0x66000000), Colors.transparent],
                  ),
                ),
              ),
            ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [Color(0xCC000000), Colors.transparent],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _kHorizontalPadding,
                    ),
                    child: _TopBar(onBack: () => SystemNavigator.pop()),
                  ),
                  const Expanded(
                    child: LongPressZone(child: SizedBox.expand()),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _kHorizontalPadding,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: _BottomMeta(data: data)),
                        _SideActions(data: data),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _kHorizontalPadding,
                      10,
                      _kHorizontalPadding,
                      0,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(1),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 1.5,
                        backgroundColor: Colors.white24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  _BottomBar(data: data, onViewsTap: _openInsights),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          ),
          const Text(
            'Your reels',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const IgAssetIcon(IgIconAssets.camera, size: 26),
          ),
        ],
      ),
    );
  }
}

/// Like, Comment, Repost, Share, Save, 2-line menu, static audio disc
class _SideActions extends StatelessWidget {
  const _SideActions({required this.data});

  final InsightData data;

  static const double _iconSize = 40;
  static const double _gap = 15;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LikeAction(initialLikes: data.likes),
        const SizedBox(height: _gap),
        _Action.asset(
          asset: IgIconAssets.comment,
          label: data.comments > 0
              ? IgFormat.compactNumber(data.comments)
              : '',
        ),
        const SizedBox(height: _gap),
        _Action.asset(
          asset: IgIconAssets.repost,
          label: IgFormat.compactNumber(data.reposts),
        ),
        const SizedBox(height: _gap),
        _Action.asset(
          asset: IgIconAssets.share,
          label: IgFormat.compactNumber(data.shares),
        ),
        const SizedBox(height: _gap),
        _Action.asset(
          asset: IgIconAssets.save,
          label: IgFormat.compactNumber(data.saves),
        ),
        const SizedBox(height: _gap),
        const SizedBox(
          width: _iconSize,
          height: _iconSize,
          child: Center(child: IgAssetIcon(IgIconAssets.menuLines, size: 26)),
        ),
        const SizedBox(height: 14),
        // Static — client: do not rotate
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white54, width: 1.5),
            image: DecorationImage(
              image: mediaImageProvider(data.profileImagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action.asset({required this.asset, required this.label});

  static const double _iconSize = 37;

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      child: Column(
        children: [
          SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: Center(
              child: IgAssetIcon(
                asset,
                size: _iconSize,
                opticalScale: IgAssetIcon.engagementScale,
              ),
            ),
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ] else
            const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Tappable heart: toggles filled/red like state + increments the count,
/// mirroring Instagram's like button behaviour.
class _LikeAction extends StatefulWidget {
  const _LikeAction({required this.initialLikes});

  final int initialLikes;

  @override
  State<_LikeAction> createState() => _LikeActionState();
}

class _LikeActionState extends State<_LikeAction>
    with SingleTickerProviderStateMixin {
  late int _likes;
  bool _liked = false;
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    lowerBound: 0.85,
    upperBound: 1.0,
    value: 1.0,
  );

  @override
  void initState() {
    super.initState();
    _likes = widget.initialLikes;
  }

  @override
  void didUpdateWidget(covariant _LikeAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_liked && oldWidget.initialLikes != widget.initialLikes) {
      _likes = widget.initialLikes;
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    setState(() {
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
    });
    _pop.forward(from: 0.85);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: SizedBox(
        width: 48,
        child: Column(
          children: [
            SizedBox(
              width: _Action._iconSize,
              height: _Action._iconSize,
              child: Center(
                child: ScaleTransition(
                  scale: _pop,
                  child: _liked
                      ? Icon(
                          Icons.favorite,
                          color: const Color(0xFFFF3040),
                          size: _Action._iconSize,
                        )
                      : IgAssetIcon(
                          IgIconAssets.like,
                          size: _Action._iconSize,
                          opticalScale: IgAssetIcon.engagementScale,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              IgFormat.compactNumber(_likes),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomMeta extends StatelessWidget {
  const _BottomMeta({required this.data});

  final InsightData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              profileAvatar(data, size: 36),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  data.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            data.caption,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Client bottom panel: Edits pill | eye+views stacked | boost stacked.
/// Black extends through system nav inset (edge-to-edge).
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.data, required this.onViewsTap});

  final InsightData data;
  final VoidCallback onViewsTap;

  static const double _actionIconSize = 22;
  static const double _rowHeight = 48;

  @override
  Widget build(BuildContext context) {
    final viewsText = data.viewsDisplayOverride.isNotEmpty
        ? data.viewsDisplayOverride
        : IgFormat.viewsLabel(data.views);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: Colors.black,
      padding: EdgeInsets.fromLTRB(
        _kHorizontalPadding,
        10,
        _kHorizontalPadding,
        10 + bottomInset,
      ),
      child: SizedBox(
        height: _rowHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(_rowHeight / 2),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _EditsLogo(),
                  SizedBox(width: 5),
                  Text(
                    'Get inspired on Edits',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(width: 5),
                ],
              ),
            ),
            const Spacer(),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: 'Open reel insights',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onViewsTap,
                child: SizedBox(
                  height: _rowHeight,
                  width: 76,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const IgAssetIcon(
                        IgIconAssets.eye,
                        size: _actionIconSize,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        viewsText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: _rowHeight,
              width: 56,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IgAssetIcon(IgIconAssets.boost, size: _actionIconSize),
                  SizedBox(height: 4),
                  Text(
                    'Boost',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Instagram Edits app mark — gradient ring + dual bars (not a solid pink box).
class _EditsLogo extends StatelessWidget {
  const _EditsLogo();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      IgIconAssets.edits,
      width: 28,
      height: 28,
      filterQuality: FilterQuality.high,
    );
  }
}
