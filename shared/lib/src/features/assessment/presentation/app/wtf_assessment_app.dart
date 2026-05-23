import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../data/di/assessment_service_locator.dart';
import '../../domain/enums/app_enums.dart';
import '../router/assessment_router.dart';

class WtfAssessmentApp extends StatelessWidget {
  const WtfAssessmentApp({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: AssessmentServiceLocator.configure(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        return BlocProvider(
          create: (_) => getIt<AssessmentViewModel>(),
          child: _MaterialApp(flavor: flavor),
        );
      },
    );
  }
}

class _MaterialApp extends StatelessWidget {
  const _MaterialApp({required this.flavor});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    final seed = flavor == AppFlavor.guru
        ? const Color(0xFF1769E0)
        : const Color(0xFFE50914);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: flavor == AppFlavor.guru ? 'Guru App' : 'Trainer App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          primary: seed,
          secondary: const Color(0xFF16A34A),
          error: const Color(0xFFDC2626),
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(margin: EdgeInsets.zero),
      ),
      routerConfig: AssessmentRouter.build(flavor),
    );
  }
}
