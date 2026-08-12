class LabeledPercent {
  final String label;
  final double percent;

  const LabeledPercent({required this.label, required this.percent});

  factory LabeledPercent.fromJson(Map<String, dynamic> json) => LabeledPercent(
        label: json['label'] as String,
        percent: (json['percent'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {'label': label, 'percent': percent};

  LabeledPercent copyWith({String? label, double? percent}) => LabeledPercent(
        label: label ?? this.label,
        percent: percent ?? this.percent,
      );
}

class ImpactRate {
  final String key;
  final String title;
  final double percent;
  final String status; // Higher | Typical | Lower
  final bool positive; // green when true for Higher

  const ImpactRate({
    required this.key,
    required this.title,
    required this.percent,
    required this.status,
    this.positive = false,
  });

  factory ImpactRate.fromJson(Map<String, dynamic> json) => ImpactRate(
        key: json['key'] as String,
        title: json['title'] as String,
        percent: (json['percent'] as num).toDouble(),
        status: json['status'] as String,
        positive: json['positive'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'percent': percent,
        'status': status,
        'positive': positive,
      };

  ImpactRate copyWith({
    String? key,
    String? title,
    double? percent,
    String? status,
    bool? positive,
  }) =>
      ImpactRate(
        key: key ?? this.key,
        title: title ?? this.title,
        percent: percent ?? this.percent,
        status: status ?? this.status,
        positive: positive ?? this.positive,
      );
}

class ViewsSeries {
  final List<double> thisReel;
  final List<double> typicalReel;
  final List<String> dateLabels;

  const ViewsSeries({
    required this.thisReel,
    required this.typicalReel,
    required this.dateLabels,
  });

  factory ViewsSeries.fromJson(Map<String, dynamic> json) => ViewsSeries(
        thisReel: (json['thisReel'] as List).map((e) => (e as num).toDouble()).toList(),
        typicalReel:
            (json['typicalReel'] as List).map((e) => (e as num).toDouble()).toList(),
        dateLabels: (json['dateLabels'] as List).map((e) => e as String).toList(),
      );

  Map<String, dynamic> toJson() => {
        'thisReel': thisReel,
        'typicalReel': typicalReel,
        'dateLabels': dateLabels,
      };

  ViewsSeries copyWith({
    List<double>? thisReel,
    List<double>? typicalReel,
    List<String>? dateLabels,
  }) =>
      ViewsSeries(
        thisReel: thisReel ?? this.thisReel,
        typicalReel: typicalReel ?? this.typicalReel,
        dateLabels: dateLabels ?? this.dateLabels,
      );
}

class InsightData {
  // Profile
  final String username;
  final String caption;
  final String profileImagePath; // asset: or file path
  final String thumbnailPath;
  final String videoPath;

  // Counts
  final int likes;
  final int comments;
  final int reposts;
  final int shares;
  final int saves;
  final int profileVisits;
  final int follows;
  final int views;
  final int viewers;
  final int averageWatchSeconds;
  final String viewsDisplayOverride; // empty => auto format

  // Duration for charts
  final int durationSeconds;

  // Impact rates
  final List<ImpactRate> impactRates;

  // Sources
  final List<LabeledPercent> viewSources;

  // Audience
  final double followersPercent;
  final double nonFollowersPercent;
  final List<LabeledPercent> ageBreakdown;
  final List<LabeledPercent> countryBreakdown;
  final List<LabeledPercent> genderBreakdown;

  // Charts
  final ViewsSeries viewsAll;
  final ViewsSeries viewsFollowers;
  final ViewsSeries viewsNonFollowers;
  final List<double> retentionCurve; // 0-100
  final List<double> likesTimingCurve; // percentages

  const InsightData({
    required this.username,
    required this.caption,
    required this.profileImagePath,
    required this.thumbnailPath,
    required this.videoPath,
    required this.likes,
    required this.comments,
    required this.reposts,
    required this.shares,
    required this.saves,
    required this.profileVisits,
    required this.follows,
    required this.views,
    required this.viewers,
    required this.averageWatchSeconds,
    this.viewsDisplayOverride = '',
    required this.durationSeconds,
    required this.impactRates,
    required this.viewSources,
    required this.followersPercent,
    required this.nonFollowersPercent,
    required this.ageBreakdown,
    required this.countryBreakdown,
    required this.genderBreakdown,
    required this.viewsAll,
    required this.viewsFollowers,
    required this.viewsNonFollowers,
    required this.retentionCurve,
    required this.likesTimingCurve,
  });

  factory InsightData.seed() => InsightData(
        username: 'mememaschine3',
        caption: '😂😂…',
        profileImagePath: 'asset:assets/images/profile.png',
        thumbnailPath: 'asset:assets/images/thumbnail.png',
        // Bundled sample so cold start plays video (Admin can replace)
        videoPath: 'asset:assets/video/sample_reel.mp4',
        likes: 32,
        comments: 0,
        reposts: 3,
        shares: 59,
        saves: 6,
        profileVisits: 3,
        follows: 0,
        views: 2532,
        viewers: 1924,
        averageWatchSeconds: 7,
        viewsDisplayOverride: '2.5K views',
        durationSeconds: 17,
        impactRates: const [
          ImpactRate(
            key: 'skip',
            title: 'Skip rate',
            percent: 42.4,
            status: 'Higher',
            positive: false,
          ),
          ImpactRate(
            key: 'share',
            title: 'Share rate',
            percent: 3.0,
            status: 'Higher',
            positive: true,
          ),
          ImpactRate(
            key: 'like',
            title: 'Like rate',
            percent: 1.6,
            status: 'Higher',
            positive: true,
          ),
          ImpactRate(
            key: 'save',
            title: 'Save rate',
            percent: 0.3,
            status: 'Higher',
            positive: true,
          ),
          ImpactRate(
            key: 'repost',
            title: 'Repost rate',
            percent: 0.2,
            status: 'Higher',
            positive: true,
          ),
          ImpactRate(
            key: 'comment',
            title: 'Comment rate',
            percent: 0.0,
            status: 'Typical',
            positive: false,
          ),
        ],
        viewSources: const [
          LabeledPercent(label: 'Feed', percent: 49.9),
          LabeledPercent(label: 'Profile', percent: 28.1),
          LabeledPercent(label: 'Reels tab', percent: 13.9),
          LabeledPercent(label: 'Stories', percent: 3.6),
          LabeledPercent(label: 'Explore', percent: 2.2),
        ],
        followersPercent: 42.8,
        nonFollowersPercent: 57.2,
        ageBreakdown: const [
          LabeledPercent(label: '13-17', percent: 2.0),
          LabeledPercent(label: '18-24', percent: 16.7),
          LabeledPercent(label: '25-34', percent: 38.6),
          LabeledPercent(label: '35-44', percent: 23.7),
          LabeledPercent(label: '45-54', percent: 10.9),
          LabeledPercent(label: '55-64', percent: 6.2),
          LabeledPercent(label: '65+', percent: 1.9),
        ],
        countryBreakdown: const [
          LabeledPercent(label: 'Germany', percent: 78.3),
          LabeledPercent(label: 'Austria', percent: 8.7),
          LabeledPercent(label: 'Switzerland', percent: 5.9),
          LabeledPercent(label: 'India', percent: 0.6),
          LabeledPercent(label: 'Morocco', percent: 0.6),
        ],
        genderBreakdown: const [
          LabeledPercent(label: 'Men', percent: 75.2),
          LabeledPercent(label: 'Women', percent: 24.8),
        ],
        viewsAll: const ViewsSeries(
          // Client WA0039: magenta ~15% width (overlap early), typical
          // rises then plateaus clearly under the 2K line by 2h.
          dateLabels: ['0', '1h', '2h'],
          thisReel: [0, 200, 400, 620],
          typicalReel: [
            0,
            200,
            400,
            620,
            820,
            1000,
            1160,
            1300,
            1420,
            1520,
            1600,
            1660,
            1710,
            1750,
            1785,
            1815,
            1840,
            1860,
            1875,
            1885,
            1900,
          ],
        ),
        viewsFollowers: const ViewsSeries(
          dateLabels: ['0', '1h', '2h'],
          thisReel: [0, 80, 150, 230],
          typicalReel: [
            0,
            80,
            150,
            230,
            310,
            390,
            460,
            520,
            570,
            610,
            645,
            675,
            700,
            720,
            740,
            755,
            770,
            780,
            790,
            800,
            810,
          ],
        ),
        viewsNonFollowers: const ViewsSeries(
          dateLabels: ['0', '1h', '2h'],
          thisReel: [0, 120, 250, 390],
          typicalReel: [
            0,
            120,
            250,
            390,
            520,
            640,
            750,
            850,
            930,
            1000,
            1055,
            1100,
            1135,
            1165,
            1190,
            1210,
            1225,
            1240,
            1250,
            1260,
            1270,
          ],
        ),
        retentionCurve: const [
          100,
          85,
          68,
          55,
          48,
          42,
          38,
          34,
          30,
          27,
          24,
          22,
          20,
          17,
          15,
          13,
          11,
          10,
        ],
        likesTimingCurve: const [
          13,
          16,
          12,
          9,
          7,
          5,
          3,
          2,
          1,
          0.5,
          4,
          7,
          5,
          3,
          2.5,
          2,
          2.5,
          3,
        ],
      );

  factory InsightData.fromJson(Map<String, dynamic> json) => InsightData(
        username: json['username'] as String,
        caption: json['caption'] as String,
        profileImagePath: json['profileImagePath'] as String,
        thumbnailPath: json['thumbnailPath'] as String,
        videoPath: json['videoPath'] as String,
        likes: json['likes'] as int,
        comments: json['comments'] as int,
        reposts: json['reposts'] as int,
        shares: json['shares'] as int,
        saves: json['saves'] as int,
        profileVisits: json['profileVisits'] as int,
        follows: json['follows'] as int,
        views: json['views'] as int,
        viewers: json['viewers'] as int,
        averageWatchSeconds: json['averageWatchSeconds'] as int,
        viewsDisplayOverride: json['viewsDisplayOverride'] as String? ?? '',
        durationSeconds: json['durationSeconds'] as int,
        impactRates: (json['impactRates'] as List)
            .map((e) => ImpactRate.fromJson(e as Map<String, dynamic>))
            .toList(),
        viewSources: (json['viewSources'] as List)
            .map((e) => LabeledPercent.fromJson(e as Map<String, dynamic>))
            .toList(),
        followersPercent: (json['followersPercent'] as num).toDouble(),
        nonFollowersPercent: (json['nonFollowersPercent'] as num).toDouble(),
        ageBreakdown: (json['ageBreakdown'] as List)
            .map((e) => LabeledPercent.fromJson(e as Map<String, dynamic>))
            .toList(),
        countryBreakdown: (json['countryBreakdown'] as List)
            .map((e) => LabeledPercent.fromJson(e as Map<String, dynamic>))
            .toList(),
        genderBreakdown: (json['genderBreakdown'] as List)
            .map((e) => LabeledPercent.fromJson(e as Map<String, dynamic>))
            .toList(),
        viewsAll: ViewsSeries.fromJson(json['viewsAll'] as Map<String, dynamic>),
        viewsFollowers:
            ViewsSeries.fromJson(json['viewsFollowers'] as Map<String, dynamic>),
        viewsNonFollowers:
            ViewsSeries.fromJson(json['viewsNonFollowers'] as Map<String, dynamic>),
        retentionCurve:
            (json['retentionCurve'] as List).map((e) => (e as num).toDouble()).toList(),
        likesTimingCurve:
            (json['likesTimingCurve'] as List).map((e) => (e as num).toDouble()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'username': username,
        'caption': caption,
        'profileImagePath': profileImagePath,
        'thumbnailPath': thumbnailPath,
        'videoPath': videoPath,
        'likes': likes,
        'comments': comments,
        'reposts': reposts,
        'shares': shares,
        'saves': saves,
        'profileVisits': profileVisits,
        'follows': follows,
        'views': views,
        'viewers': viewers,
        'averageWatchSeconds': averageWatchSeconds,
        'viewsDisplayOverride': viewsDisplayOverride,
        'durationSeconds': durationSeconds,
        'impactRates': impactRates.map((e) => e.toJson()).toList(),
        'viewSources': viewSources.map((e) => e.toJson()).toList(),
        'followersPercent': followersPercent,
        'nonFollowersPercent': nonFollowersPercent,
        'ageBreakdown': ageBreakdown.map((e) => e.toJson()).toList(),
        'countryBreakdown': countryBreakdown.map((e) => e.toJson()).toList(),
        'genderBreakdown': genderBreakdown.map((e) => e.toJson()).toList(),
        'viewsAll': viewsAll.toJson(),
        'viewsFollowers': viewsFollowers.toJson(),
        'viewsNonFollowers': viewsNonFollowers.toJson(),
        'retentionCurve': retentionCurve,
        'likesTimingCurve': likesTimingCurve,
      };

  InsightData copyWith({
    String? username,
    String? caption,
    String? profileImagePath,
    String? thumbnailPath,
    String? videoPath,
    int? likes,
    int? comments,
    int? reposts,
    int? shares,
    int? saves,
    int? profileVisits,
    int? follows,
    int? views,
    int? viewers,
    int? averageWatchSeconds,
    String? viewsDisplayOverride,
    int? durationSeconds,
    List<ImpactRate>? impactRates,
    List<LabeledPercent>? viewSources,
    double? followersPercent,
    double? nonFollowersPercent,
    List<LabeledPercent>? ageBreakdown,
    List<LabeledPercent>? countryBreakdown,
    List<LabeledPercent>? genderBreakdown,
    ViewsSeries? viewsAll,
    ViewsSeries? viewsFollowers,
    ViewsSeries? viewsNonFollowers,
    List<double>? retentionCurve,
    List<double>? likesTimingCurve,
  }) =>
      InsightData(
        username: username ?? this.username,
        caption: caption ?? this.caption,
        profileImagePath: profileImagePath ?? this.profileImagePath,
        thumbnailPath: thumbnailPath ?? this.thumbnailPath,
        videoPath: videoPath ?? this.videoPath,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        reposts: reposts ?? this.reposts,
        shares: shares ?? this.shares,
        saves: saves ?? this.saves,
        profileVisits: profileVisits ?? this.profileVisits,
        follows: follows ?? this.follows,
        views: views ?? this.views,
        viewers: viewers ?? this.viewers,
        averageWatchSeconds: averageWatchSeconds ?? this.averageWatchSeconds,
        viewsDisplayOverride: viewsDisplayOverride ?? this.viewsDisplayOverride,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        impactRates: impactRates ?? this.impactRates,
        viewSources: viewSources ?? this.viewSources,
        followersPercent: followersPercent ?? this.followersPercent,
        nonFollowersPercent: nonFollowersPercent ?? this.nonFollowersPercent,
        ageBreakdown: ageBreakdown ?? this.ageBreakdown,
        countryBreakdown: countryBreakdown ?? this.countryBreakdown,
        genderBreakdown: genderBreakdown ?? this.genderBreakdown,
        viewsAll: viewsAll ?? this.viewsAll,
        viewsFollowers: viewsFollowers ?? this.viewsFollowers,
        viewsNonFollowers: viewsNonFollowers ?? this.viewsNonFollowers,
        retentionCurve: retentionCurve ?? this.retentionCurve,
        likesTimingCurve: likesTimingCurve ?? this.likesTimingCurve,
      );

  bool get isAssetProfile => profileImagePath.startsWith('asset:');
  bool get isAssetThumb => thumbnailPath.startsWith('asset:');
  bool get isAssetVideo => videoPath.startsWith('asset:');

  String get profileResolved =>
      isAssetProfile ? profileImagePath.substring(6) : profileImagePath;
  String get thumbResolved =>
      isAssetThumb ? thumbnailPath.substring(6) : thumbnailPath;
  String get videoResolved =>
      isAssetVideo ? videoPath.substring(6) : videoPath;
}
