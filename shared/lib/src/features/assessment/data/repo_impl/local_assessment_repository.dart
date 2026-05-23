import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../application/bloc/assessment_state.dart';
import '../../domain/repo/assessment_repository.dart';

class LocalAssessmentRepository implements AssessmentRepository {
  LocalAssessmentRepository(this._prefs);

  static const _key = 'wtf_flutter_test_state_v1';
  final SharedPreferences _prefs;
  final _events = StreamController<AssessmentState>.broadcast();

  @override
  Stream<AssessmentState> get events => _events.stream;

  @override
  AssessmentState load() {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      return AssessmentState.seed();
    }
    return AssessmentState.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Future<void> save(AssessmentState state) async {
    await _prefs.setString(_key, jsonEncode(state.toJson()));
    _events.add(state);
  }
}
