import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (const bool.fromEnvironment('USE_FIREBASE')) {
    await Firebase.initializeApp();
  }
  runApp(const WtfAssessmentApp(flavor: AppFlavor.trainer));
}
