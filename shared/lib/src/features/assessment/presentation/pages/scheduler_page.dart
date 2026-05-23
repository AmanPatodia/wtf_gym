import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/validators/scheduler_validator.dart';
import '../../utils/date_time_utils.dart';
import '../widgets/widgets.dart';

class SchedulerPage extends StatefulWidget {
  const SchedulerPage({super.key});

  @override
  State<SchedulerPage> createState() => _SchedulerPageState();
}

class _SchedulerPageState extends State<SchedulerPage> {
  late DateTime _selected = nextSlot();
  final _note = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    final slots = nextSlots();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle('Schedule with Aarav'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in slots)
              ChoiceChip(
                label: Text(formatDateTime(slot)),
                selected: slot == _selected,
                onSelected: (_) => setState(() => _selected = slot),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          maxLength: 140,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Note',
            hintText: 'Focus area or constraint',
          ),
        ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () async {
            final viewModel = context.read<AssessmentViewModel>();
            final error = SchedulerValidator.validate(
              scheduledAt: _selected,
              note: _note.text,
              existingRequests: viewModel.state.requests,
            );
            if (error != null) {
              setState(() => _error = error);
              return;
            }
            await viewModel.createRequest(_selected, _note.text);
            _note.clear();
            setState(() => _error = null);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Call requested. Waiting for trainer approval.',
                  ),
                ),
              );
            }
          },
          icon: const Icon(Icons.event_available_outlined),
          label: const Text('Request call'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }
}
