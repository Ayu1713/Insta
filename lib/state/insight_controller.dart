import 'package:flutter/foundation.dart';

import '../data/models/insight_data.dart';
import '../data/repositories/insight_repository.dart';

class InsightController extends ChangeNotifier {
  InsightController(this._repo);

  final InsightRepository _repo;
  InsightData _data = InsightData.seed();
  bool _loading = true;
  String? _error;

  InsightData get data => _data;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    try {
      _data = await _repo.load();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _data = InsightData.seed();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> update(InsightData next) async {
    _data = next;
    notifyListeners();
    await _repo.save(next);
  }

  Future<void> patch(InsightData Function(InsightData current) builder) async {
    await update(builder(_data));
  }

  Future<String> persistMedia(String sourcePath, String name) {
    return _repo.persistMedia(sourcePath, name);
  }

  Future<void> reset() async {
    await _repo.resetToSeed();
    _data = InsightData.seed();
    notifyListeners();
  }
}
