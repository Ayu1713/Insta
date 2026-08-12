import 'package:flutter_test/flutter_test.dart';
import 'package:reel_insights/data/models/insight_data.dart';

void main() {
  test('admin-like copyWith updates all client-visible metrics', () {
    final d = InsightData.seed().copyWith(
      username: 'uni_demo',
      caption: 'capstone',
      likes: 99,
      comments: 5,
      reposts: 7,
      shares: 11,
      saves: 13,
      profileVisits: 21,
      follows: 2,
      views: 9999,
      viewers: 8888,
      averageWatchSeconds: 12,
      durationSeconds: 20,
      viewsDisplayOverride: '9.9K views',
      followersPercent: 40.0,
      nonFollowersPercent: 60.0,
      retentionCurve: [100, 50, 10],
      likesTimingCurve: [5, 15, 8],
      viewSources: const [LabeledPercent(label: 'Feed', percent: 55.0)],
      ageBreakdown: const [LabeledPercent(label: '18-24', percent: 50.0)],
      countryBreakdown: const [LabeledPercent(label: 'India', percent: 90.0)],
      genderBreakdown: const [LabeledPercent(label: 'Men', percent: 70.0)],
      impactRates: [
        InsightData.seed().impactRates.first.copyWith(percent: 10.0, status: 'Lower'),
        ...InsightData.seed().impactRates.skip(1),
      ],
      viewsAll: const ViewsSeries(
        thisReel: [0, 100, 200],
        typicalReel: [0, 300, 400],
        dateLabels: ['A', 'B', 'C'],
      ),
    );
    expect(d.username, 'uni_demo');
    expect(d.likes, 99);
    expect(d.viewsDisplayOverride, '9.9K views');
    expect(d.followersPercent, 40.0);
    expect(d.retentionCurve, [100, 50, 10]);
    expect(d.viewsAll.dateLabels, ['A', 'B', 'C']);
    expect(d.impactRates.first.percent, 10.0);
    expect(d.countryBreakdown.first.label, 'India');
  });

  test('seed admin defaults match screenshots', () {
    final d = InsightData.seed();
    expect(d.profileVisits, 3);
    expect(d.videoPath.startsWith('asset:'), true);
  });
}
