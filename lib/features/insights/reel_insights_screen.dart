import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/instagram_theme.dart';
import '../../state/insight_controller.dart';
import '../../widgets/ig_icons.dart';
import '../../widgets/long_press_detector.dart';
import 'tabs/audience_tab.dart';
import 'tabs/engagement_tab.dart';
import 'tabs/overview_tab.dart';
import 'widgets/insights_header.dart';

class ReelInsightsScreen extends StatefulWidget {
  const ReelInsightsScreen({super.key});

  @override
  State<ReelInsightsScreen> createState() => _ReelInsightsScreenState();
}

class _ReelInsightsScreenState extends State<ReelInsightsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<InsightController>().data;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: IgColors.background,
        body: SafeArea(
          child: LongPressZone(
            child: Column(
              children: [
                _InsightsAppBar(onBack: () => Navigator.of(context).pop()),
                Expanded(
                  child: NestedScrollView(
                    headerSliverBuilder: (context, innerBoxIsScrolled) {
                      return [
                        SliverToBoxAdapter(child: InsightsHeader(data: data)),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _PinnedTabBarDelegate(
                            TabBar(
                              controller: _tabs,
                              labelColor: IgColors.textPrimary,
                              unselectedLabelColor: IgColors.tabInactive,
                              indicatorColor: IgColors.textPrimary,
                              indicatorSize: TabBarIndicatorSize.label,
                              indicator: const UnderlineTabIndicator(
                                borderSide: BorderSide(
                                  width: 2,
                                  color: IgColors.textPrimary,
                                ),
                              ),
                              indicatorWeight: 2,
                              dividerColor: IgColors.divider,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              labelStyle: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                              unselectedLabelStyle: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                              tabs: const [
                                Tab(text: 'Overview'),
                                Tab(text: 'Engagement'),
                                Tab(text: 'Audience'),
                              ],
                            ),
                          ),
                        ),
                      ];
                    },
                    body: TabBarView(
                      controller: _tabs,
                      children: [
                        OverviewTab(data: data),
                        EngagementTab(data: data),
                        AudienceTab(data: data),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightsAppBar extends StatelessWidget {
  const _InsightsAppBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          _BarIconButton(
            onPressed: onBack,
            child: const Icon(Icons.arrow_back, size: 24),
          ),
          const Expanded(
            child: Text(
              'Reel insights',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                height: 1.1,
              ),
            ),
          ),
          _BarIconButton(
            onPressed: () {},
            child: const IgAssetIcon(
              IgIconAssets.boost,
              size: 24,
              color: IgColors.textPrimary,
            ),
          ),
          _BarIconButton(
            onPressed: () {},
            child: const Icon(Icons.more_vert, size: 24),
          ),
        ],
      ),
    );
  }
}

/// Plain tappable icon — avoids Material 3 [IconButton] filled/tonal chrome
/// that was rendering a grey square behind the chart icon.
class _BarIconButton extends StatelessWidget {
  const _BarIconButton({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: SizedBox(width: 48, height: 48, child: Center(child: child)),
    );
  }
}

class _PinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  _PinnedTabBarDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(color: IgColors.background, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _PinnedTabBarDelegate oldDelegate) {
    return tabBar != oldDelegate.tabBar;
  }
}
