import 'package:flutter_test/flutter_test.dart';
import 'package:reel_insights/core/formatters.dart';
import 'package:reel_insights/data/models/insight_data.dart';

void main() {
  test('seed data matches screenshot defaults', () {
    final d = InsightData.seed();
    expect(d.username, 'mememaschine3');
    expect(d.likes, 32);
    expect(d.comments, 0);
    expect(d.reposts, 3);
    expect(d.shares, 59);
    expect(d.saves, 6);
    expect(d.views, 2532);
    expect(d.viewers, 1924);
    expect(d.averageWatchSeconds, 7);
    expect(d.follows, 0);
    expect(d.profileVisits, 3);
    expect(d.durationSeconds, 17);
    expect(d.followersPercent, 42.8);
    expect(d.nonFollowersPercent, 57.2);
    expect(d.impactRates.length, 6);
    expect(d.viewSources.length, 5);
    expect(d.ageBreakdown.length, 7);
    expect(d.countryBreakdown.length, 5);
    expect(d.genderBreakdown.length, 2);
    expect(d.viewsDisplayOverride, '2.5K views');
    expect(d.videoPath, 'asset:assets/video/sample_reel.mp4');
  });

  test('InsightData JSON round-trip preserves fields', () {
    final original = InsightData.seed();
    final restored = InsightData.fromJson(original.toJson());
    expect(restored.username, original.username);
    expect(restored.likes, original.likes);
    expect(restored.views, original.views);
    expect(restored.impactRates.first.percent, 42.4);
    expect(restored.viewSources.first.label, 'Feed');
    expect(restored.retentionCurve.first, 100);
    expect(restored.viewsAll.thisReel.last, 620);
    expect(restored.viewsAll.typicalReel.last, 1900);
    expect(restored.viewsAll.dateLabels, ['0', '1h', '2h']);
    expect(restored.viewsAll.thisReel.length, 4);
    expect(restored.viewsAll.typicalReel.length, 21);
    expect(restored.viewsAll.thisReel.length < restored.viewsAll.typicalReel.length, isTrue);
    expect(restored.genderBreakdown.last.percent, 24.8);
  });

  test('formatters compact and percent', () {
    expect(IgFormat.compactNumber(36), '36');
    expect(IgFormat.compactNumber(1300), '1.3K');
    expect(IgFormat.compactNumber(3300), '3.3K');
    expect(IgFormat.compactNumber(2532), '2.5K');
    expect(IgFormat.compactNumber(24200), '24.2K');
    expect(IgFormat.compactNumber(50900), '50.9K');
    expect(IgFormat.viewsLabel(2532), '2.5K views');
    expect(IgFormat.percent(42.4), '42.4%');
    expect(IgFormat.seconds(7), '7s');
    expect(IgFormat.durationLabel(17), '0:17');
  });

  test('copyWith updates profile fields used by admin', () {
    final d = InsightData.seed().copyWith(
      username: 'demo_channel',
      likes: 99,
      profileImagePath: '/tmp/p.png',
    );
    expect(d.username, 'demo_channel');
    expect(d.likes, 99);
    expect(d.profileImagePath, '/tmp/p.png');
    expect(d.views, 2532);
  });
}
