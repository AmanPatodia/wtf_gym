import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/models/session_log.dart';
import '../../utils/date_time_utils.dart';

class SessionTile extends StatelessWidget {
  const SessionTile({required this.session, super.key});

  final SessionLog session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.receipt_long_outlined),
        title: Text('${session.durationMinutes} min session'),
        subtitle: Text(
          '${formatDateTime(session.startedAt)} • ${session.notes}',
        ),
        trailing: Text('★ ${session.rating}/5'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => _SessionDialog(session: session),
        ),
      ),
    );
  }
}

class _SessionDialog extends StatefulWidget {
  const _SessionDialog({required this.session});

  final SessionLog session;

  @override
  State<_SessionDialog> createState() => _SessionDialogState();
}

class _SessionDialogState extends State<_SessionDialog> {
  late double _rating = widget.session.rating.toDouble();
  late final TextEditingController _notes = TextEditingController(
    text: widget.session.notes,
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Session detail'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${widget.session.durationMinutes} minutes'),
          Slider(
            value: _rating,
            min: 1,
            max: 5,
            divisions: 4,
            label: _rating.round().toString(),
            onChanged: (value) => setState(() => _rating = value),
          ),
          TextField(
            controller: _notes,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            context.read<AssessmentViewModel>().updateSession(
              widget.session.id,
              _rating.round(),
              _notes.text,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Session saved to your logs.')),
            );
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }
}
