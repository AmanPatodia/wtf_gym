import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../widgets/widgets.dart';

class DevPanelPage extends StatelessWidget {
  const DevPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('Build info'),
          const ListTile(
            title: Text('Flutter'),
            subtitle: Text('3.41.7 stable'),
          ),
          const ListTile(
            title: Text('100ms token server'),
            subtitle: Text('http://localhost:8080/token'),
          ),
          const ListTile(
            title: Text('HMS_APP_SECRET'),
            subtitle: Text('********'),
          ),
          const ListTile(
            title: Text('Firebase mode'),
            subtitle: Text('masked • enable with USE_FIREBASE=true'),
          ),
          const SectionTitle('Structured logs'),
          for (final log in state.logs.reversed)
            ListTile(dense: true, title: Text(log)),
        ],
      ),
    );
  }
}
