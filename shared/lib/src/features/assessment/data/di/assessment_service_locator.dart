import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../application/bloc/assessment_view_model.dart';
import '../../domain/repo/assessment_repository.dart';
import '../network/assessment_api_service.dart';
import '../repo_impl/firebase_assessment_repository.dart';
import '../repo_impl/local_assessment_repository.dart';

final getIt = GetIt.instance;

class AssessmentServiceLocator {
  const AssessmentServiceLocator._();

  static const useFirebase = bool.fromEnvironment('USE_FIREBASE');

  static Future<void> configure() async {
    if (!getIt.isRegistered<SharedPreferences>()) {
      final preferences = await SharedPreferences.getInstance();
      getIt.registerSingleton<SharedPreferences>(preferences);
    }
    if (!getIt.isRegistered<AssessmentApiService>()) {
      getIt.registerLazySingleton<AssessmentApiService>(
        AssessmentApiService.new,
      );
    }
    if (useFirebase && !getIt.isRegistered<FirebaseFirestore>()) {
      getIt.registerLazySingleton<FirebaseFirestore>(
        () => FirebaseFirestore.instance,
      );
    }
    if (!getIt.isRegistered<AssessmentRepository>()) {
      getIt.registerLazySingleton<AssessmentRepository>(
        () => useFirebase
            ? FirebaseAssessmentRepository(getIt<FirebaseFirestore>())
            : LocalAssessmentRepository(getIt<SharedPreferences>()),
      );
    }
    if (!getIt.isRegistered<AssessmentViewModel>()) {
      getIt.registerFactory<AssessmentViewModel>(
        () => AssessmentViewModel(getIt<AssessmentRepository>()),
      );
    }
  }
}
