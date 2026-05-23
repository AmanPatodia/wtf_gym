import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../widgets/widgets.dart';

class MembersPage extends StatelessWidget {
  const MembersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('CRM members'),
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(state.member.avatar)),
              title: Text(state.member.name),
              subtitle: Text(state.member.goal),
            ),
          ),
        ],
      ),
    );
  }
}
