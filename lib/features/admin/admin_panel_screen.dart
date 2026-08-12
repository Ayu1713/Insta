import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/instagram_theme.dart';
import '../../data/models/insight_data.dart';
import '../../state/insight_controller.dart';
import '../../widgets/media_image.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  late InsightData _draft;
  final _picker = ImagePicker();
  bool _saving = false;

  // Controllers for simple text fields
  late final TextEditingController _username;
  late final TextEditingController _caption;
  late final TextEditingController _viewsOverride;
  late final Map<String, TextEditingController> _ints = {};
  late final Map<String, TextEditingController> _doubles = {};
  late final TextEditingController _retentionCsv;
  late final TextEditingController _likesCsv;
  late final TextEditingController _viewsAllThis;
  late final TextEditingController _viewsAllTypical;
  late final TextEditingController _viewsFolThis;
  late final TextEditingController _viewsFolTypical;
  late final TextEditingController _viewsNonThis;
  late final TextEditingController _viewsNonTypical;
  late final TextEditingController _dateLabels;
  late final List<TextEditingController> _ageLabels = [];
  late final List<TextEditingController> _agePercents = [];
  late final List<TextEditingController> _countryLabels = [];
  late final List<TextEditingController> _countryPercents = [];
  late final List<TextEditingController> _genderLabels = [];
  late final List<TextEditingController> _genderPercents = [];
  late final List<TextEditingController> _sourceLabels = [];
  late final List<TextEditingController> _sourcePercents = [];
  late final List<TextEditingController> _impactPercents = [];
  late final List<TextEditingController> _impactStatus = [];

  @override
  void initState() {
    super.initState();
    _draft = context.read<InsightController>().data;
    _username = TextEditingController(text: _draft.username);
    _caption = TextEditingController(text: _draft.caption);
    _viewsOverride = TextEditingController(text: _draft.viewsDisplayOverride);

    void i(String k, int v) => _ints[k] = TextEditingController(text: '$v');
    i('likes', _draft.likes);
    i('comments', _draft.comments);
    i('reposts', _draft.reposts);
    i('shares', _draft.shares);
    i('saves', _draft.saves);
    i('profileVisits', _draft.profileVisits);
    i('follows', _draft.follows);
    i('views', _draft.views);
    i('viewers', _draft.viewers);
    i('averageWatchSeconds', _draft.averageWatchSeconds);
    i('durationSeconds', _draft.durationSeconds);

    _doubles['followersPercent'] = TextEditingController(
      text: '${_draft.followersPercent}',
    );
    _doubles['nonFollowersPercent'] = TextEditingController(
      text: '${_draft.nonFollowersPercent}',
    );

    _retentionCsv = TextEditingController(
      text: _draft.retentionCurve.map(_fmt).join(', '),
    );
    _likesCsv = TextEditingController(
      text: _draft.likesTimingCurve.map(_fmt).join(', '),
    );
    _viewsAllThis = TextEditingController(
      text: _draft.viewsAll.thisReel.map(_fmt).join(', '),
    );
    _viewsAllTypical = TextEditingController(
      text: _draft.viewsAll.typicalReel.map(_fmt).join(', '),
    );
    _viewsFolThis = TextEditingController(
      text: _draft.viewsFollowers.thisReel.map(_fmt).join(', '),
    );
    _viewsFolTypical = TextEditingController(
      text: _draft.viewsFollowers.typicalReel.map(_fmt).join(', '),
    );
    _viewsNonThis = TextEditingController(
      text: _draft.viewsNonFollowers.thisReel.map(_fmt).join(', '),
    );
    _viewsNonTypical = TextEditingController(
      text: _draft.viewsNonFollowers.typicalReel.map(_fmt).join(', '),
    );
    _dateLabels = TextEditingController(
      text: _draft.viewsAll.dateLabels.join(', '),
    );

    for (final a in _draft.ageBreakdown) {
      _ageLabels.add(TextEditingController(text: a.label));
      _agePercents.add(TextEditingController(text: _fmt(a.percent)));
    }
    for (final a in _draft.countryBreakdown) {
      _countryLabels.add(TextEditingController(text: a.label));
      _countryPercents.add(TextEditingController(text: _fmt(a.percent)));
    }
    for (final a in _draft.genderBreakdown) {
      _genderLabels.add(TextEditingController(text: a.label));
      _genderPercents.add(TextEditingController(text: _fmt(a.percent)));
    }
    for (final a in _draft.viewSources) {
      _sourceLabels.add(TextEditingController(text: a.label));
      _sourcePercents.add(TextEditingController(text: _fmt(a.percent)));
    }
    for (final r in _draft.impactRates) {
      _impactPercents.add(TextEditingController(text: _fmt(r.percent)));
      _impactStatus.add(TextEditingController(text: r.status));
    }
  }

  String _fmt(num n) {
    if (n == n.roundToDouble()) return n.toInt().toString();
    return n.toString();
  }

  int _int(String k) => int.tryParse(_ints[k]!.text.trim()) ?? 0;
  double _dbl(String k) => double.tryParse(_doubles[k]!.text.trim()) ?? 0;

  List<double> _parseCsv(String raw) {
    return raw
        .split(RegExp(r'[,;\s]+'))
        .where((e) => e.trim().isNotEmpty)
        .map((e) => double.tryParse(e.trim()) ?? 0)
        .toList();
  }

  List<String> _parseLabels(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  List<LabeledPercent> _pairLists(
    List<TextEditingController> labels,
    List<TextEditingController> percents,
  ) {
    final out = <LabeledPercent>[];
    for (var i = 0; i < labels.length; i++) {
      out.add(
        LabeledPercent(
          label: labels[i].text.trim(),
          percent: double.tryParse(percents[i].text.trim()) ?? 0,
        ),
      );
    }
    return out;
  }

  @override
  void dispose() {
    _username.dispose();
    _caption.dispose();
    _viewsOverride.dispose();
    for (final c in _ints.values) {
      c.dispose();
    }
    for (final c in _doubles.values) {
      c.dispose();
    }
    _retentionCsv.dispose();
    _likesCsv.dispose();
    _viewsAllThis.dispose();
    _viewsAllTypical.dispose();
    _viewsFolThis.dispose();
    _viewsFolTypical.dispose();
    _viewsNonThis.dispose();
    _viewsNonTypical.dispose();
    _dateLabels.dispose();
    for (final c in [
      ..._ageLabels,
      ..._agePercents,
      ..._countryLabels,
      ..._countryPercents,
      ..._genderLabels,
      ..._genderPercents,
      ..._sourceLabels,
      ..._sourcePercents,
      ..._impactPercents,
      ..._impactStatus,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage({required bool profile}) async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    final ctrl = context.read<InsightController>();
    final path = await ctrl.persistMedia(
      file.path,
      profile ? 'profile' : 'thumbnail',
    );
    if (!mounted) return;
    setState(() {
      _draft = profile
          ? _draft.copyWith(profileImagePath: path)
          : _draft.copyWith(thumbnailPath: path);
    });
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    final ctrl = context.read<InsightController>();
    final path = await ctrl.persistMedia(file.path, 'reel');
    if (!mounted) return;
    setState(() => _draft = _draft.copyWith(videoPath: path));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final rates = <ImpactRate>[];
      for (var i = 0; i < _draft.impactRates.length; i++) {
        final base = _draft.impactRates[i];
        final status = _impactStatus[i].text.trim();
        rates.add(
          base.copyWith(
            percent:
                double.tryParse(_impactPercents[i].text.trim()) ?? base.percent,
            status: status,
            positive: status.toLowerCase() == 'higher' && base.key != 'skip',
          ),
        );
      }

      final labels = _parseLabels(_dateLabels.text);
      final next = _draft.copyWith(
        username: _username.text.trim(),
        caption: _caption.text.trim(),
        viewsDisplayOverride: _viewsOverride.text.trim(),
        likes: _int('likes'),
        comments: _int('comments'),
        reposts: _int('reposts'),
        shares: _int('shares'),
        saves: _int('saves'),
        profileVisits: _int('profileVisits'),
        follows: _int('follows'),
        views: _int('views'),
        viewers: _int('viewers'),
        averageWatchSeconds: _int('averageWatchSeconds'),
        durationSeconds: _int('durationSeconds'),
        followersPercent: _dbl('followersPercent'),
        nonFollowersPercent: _dbl('nonFollowersPercent'),
        impactRates: rates,
        viewSources: _pairLists(_sourceLabels, _sourcePercents),
        ageBreakdown: _pairLists(_ageLabels, _agePercents),
        countryBreakdown: _pairLists(_countryLabels, _countryPercents),
        genderBreakdown: _pairLists(_genderLabels, _genderPercents),
        retentionCurve: _parseCsv(_retentionCsv.text),
        likesTimingCurve: _parseCsv(_likesCsv.text),
        viewsAll: ViewsSeries(
          thisReel: _parseCsv(_viewsAllThis.text),
          typicalReel: _parseCsv(_viewsAllTypical.text),
          dateLabels: labels,
        ),
        viewsFollowers: ViewsSeries(
          thisReel: _parseCsv(_viewsFolThis.text),
          typicalReel: _parseCsv(_viewsFolTypical.text),
          dateLabels: labels,
        ),
        viewsNonFollowers: ViewsSeries(
          thisReel: _parseCsv(_viewsNonThis.text),
          typicalReel: _parseCsv(_viewsNonTypical.text),
          dateLabels: labels,
        ),
      );

      await context.read<InsightController>().update(next);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Insights saved')));
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset to defaults?'),
        content: const Text(
          'This restores the seeded demo numbers from the screenshots.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<InsightController>().reset();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: IgColors.background,
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          const _Hint(
            'Hidden panel — long-press the reel or insights screen to open. '
            'Edit values below and tap Save. Charts update immediately.',
          ),
          _Section(
            title: 'Profile',
            children: [
              _field(_username, 'Username / channel name'),
              _field(_caption, 'Caption'),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: MediaImage(path: _draft.profileImagePath),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(profile: true),
                      icon: const Icon(Icons.photo),
                      label: const Text('Change profile pic'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          _Section(
            title: 'Media',
            children: [
              AspectRatio(
                aspectRatio: 9 / 12,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: MediaImage(
                    path: _draft.thumbnailPath,
                    alignment: Alignment.topCenter,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _pickImage(profile: false),
                icon: const Icon(Icons.image),
                label: const Text('Change thumbnail'),
              ),
              OutlinedButton.icon(
                onPressed: _pickVideo,
                icon: const Icon(Icons.videocam),
                label: const Text('Change reel video'),
              ),
              Text(
                'Video: ${_draft.videoPath}',
                style: const TextStyle(
                  fontSize: 11,
                  color: IgColors.textSecondary,
                ),
              ),
            ],
          ),
          _Section(
            title: 'Engagement counts',
            children: [
              _num(_ints['likes']!, 'Likes'),
              _num(_ints['comments']!, 'Comments'),
              _num(_ints['reposts']!, 'Reposts'),
              _num(_ints['shares']!, 'Shares'),
              _num(_ints['saves']!, 'Saves'),
              _num(_ints['profileVisits']!, 'Profile visits'),
              _num(_ints['follows']!, 'Follows'),
            ],
          ),
          _Section(
            title: 'Summary',
            children: [
              _num(_ints['views']!, 'Views'),
              _num(_ints['viewers']!, 'Viewers'),
              _num(_ints['averageWatchSeconds']!, 'Average watch (seconds)'),
              _num(_ints['durationSeconds']!, 'Video duration (seconds)'),
              _field(_viewsOverride, 'Views label override (e.g. 2.5K views)'),
            ],
          ),
          _Section(
            title: 'Impact rates',
            children: [
              for (var i = 0; i < _draft.impactRates.length; i++) ...[
                Text(
                  _draft.impactRates[i].title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                _num(_impactPercents[i], 'Percent'),
                _field(_impactStatus[i], 'Status (Higher / Typical / Lower)'),
                const SizedBox(height: 8),
              ],
            ],
          ),
          _Section(
            title: 'View sources %',
            children: [
              for (var i = 0; i < _sourceLabels.length; i++)
                Row(
                  children: [
                    Expanded(child: _field(_sourceLabels[i], 'Label')),
                    const SizedBox(width: 8),
                    SizedBox(width: 90, child: _num(_sourcePercents[i], '%')),
                  ],
                ),
            ],
          ),
          _Section(
            title: 'Audience',
            children: [
              _num(_doubles['followersPercent']!, 'Followers %'),
              _num(_doubles['nonFollowersPercent']!, 'Non-followers %'),
              const SizedBox(height: 8),
              const Text('Age', style: TextStyle(fontWeight: FontWeight.w700)),
              ..._pairEditors(_ageLabels, _agePercents),
              const SizedBox(height: 8),
              const Text(
                'Country',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              ..._pairEditors(_countryLabels, _countryPercents),
              const SizedBox(height: 8),
              const Text(
                'Gender',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              ..._pairEditors(_genderLabels, _genderPercents),
            ],
          ),
          _Section(
            title: 'Charts (comma-separated values)',
            children: [
              _field(
                _dateLabels,
                'X-axis labels (e.g. 0, 1h, 2h) — span the longer series',
              ),
              _field(
                _viewsAllThis,
                'Views All — This reel (can be shorter so the line ends early)',
              ),
              _field(_viewsAllTypical, 'Views All — Typical reel (full timeline)'),
              _field(_viewsFolThis, 'Views Followers — This reel'),
              _field(_viewsFolTypical, 'Views Followers — Typical reel'),
              _field(_viewsNonThis, 'Views Non-followers — This reel'),
              _field(_viewsNonTypical, 'Views Non-followers — Typical reel'),
              _field(_retentionCsv, 'Retention curve (start ~100)'),
              _field(_likesCsv, 'Likes timing curve (%)'),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _reset,
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset to screenshot defaults'),
          ),
        ],
      ),
    );
  }

  List<Widget> _pairEditors(
    List<TextEditingController> labels,
    List<TextEditingController> percents,
  ) {
    return [
      for (var i = 0; i < labels.length; i++)
        Row(
          children: [
            Expanded(child: _field(labels[i], 'Label')),
            const SizedBox(width: 8),
            SizedBox(width: 90, child: _num(percents[i], '%')),
          ],
        ),
    ];
  }

  Widget _field(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }

  Widget _num(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: IgColors.cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        initiallyExpanded: title == 'Profile' || title == 'Engagement counts',
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: children,
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}
