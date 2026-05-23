import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../application/bloc/assessment_state.dart';
import '../../domain/repo/assessment_repository.dart';

class FirebaseAssessmentRepository implements AssessmentRepository {
  FirebaseAssessmentRepository(this._firestore) {
    _subscription = _stateDoc.snapshots().listen((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return;
      }
      _events.add(AssessmentState.fromJson(data));
    });
  }

  final FirebaseFirestore _firestore;
  final _events = StreamController<AssessmentState>.broadcast();
  late final StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>
  _subscription;

  DocumentReference<Map<String, dynamic>> get _stateDoc =>
      _firestore.collection('assessment_state').doc('live');

  @override
  Stream<AssessmentState> get events => _events.stream;

  @override
  AssessmentState load() => AssessmentState.seed();

  @override
  Future<void> save(AssessmentState state) async {
    await _stateDoc.set(Map<String, dynamic>.from(state.toJson()));
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _events.close();
  }
}
