import '../../application/bloc/assessment_state.dart';

abstract class AssessmentRepository {
  Stream<AssessmentState> get events;
  AssessmentState load();
  Future<void> save(AssessmentState state);
}
