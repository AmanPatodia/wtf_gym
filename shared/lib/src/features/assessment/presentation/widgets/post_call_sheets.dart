import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/session_log.dart';

class PostCallSheet extends StatefulWidget {
  const PostCallSheet({
    required this.session,
    required this.flavor,
    super.key,
  });

  final SessionLog session;
  final AppFlavor flavor;

  @override
  State<PostCallSheet> createState() => _PostCallSheetState();
}

class _PostCallSheetState extends State<PostCallSheet> {
  int _rating = 5;
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    _rating = widget.session.rating;
    _notes.text = widget.session.notes;
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = widget.flavor == AppFlavor.guru
        ? const Color(0xFF1769E0)
        : const Color(0xFFE50914);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.flavor == AppFlavor.guru
                ? 'How was your coaching session?'
                : 'Complete Session Summary',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.flavor == AppFlavor.guru
                ? 'Rate your interaction with Aarav and add any feedback.'
                : 'DK just finished the video call. Add notes to save in history.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 20),

          if (widget.flavor == AppFlavor.guru) ...[
            // Star rating selection
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starPos = index + 1;
                final isLit = starPos <= _rating;
                return IconButton(
                  iconSize: 42,
                  icon: Icon(
                    isLit ? Icons.star : Icons.star_border,
                    color: isLit ? const Color(0xFFFBBF24) : Colors.grey.shade300,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = starPos;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _ratingText(_rating),
                style: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Session notes / feedback (optional)',
                hintText: 'Share any key insights, targets, or habits...',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
          ] else ...[
            // Trainer completion fields
            TextField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Coaching Summary & Client Notes',
                hintText: 'Enter workout review, mobility targets, and next steps...',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            // Quick suggestions
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _QuickSuggestionChip(
                  label: 'Completed mobility drills',
                  onSelected: (text) => _appendNotes(text),
                ),
                _QuickSuggestionChip(
                  label: 'Strong execution today',
                  onSelected: (text) => _appendNotes(text),
                ),
                _QuickSuggestionChip(
                  label: 'Discussed habit triggers',
                  onSelected: (text) => _appendNotes(text),
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: themeColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              context.read<AssessmentViewModel>().updateSession(
                    widget.session.id,
                    _rating,
                    _notes.text.trim(),
                  );
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    widget.flavor == AppFlavor.guru
                        ? 'Thank you for your rating!'
                        : 'Session log completed and saved.',
                  ),
                ),
              );
            },
            child: Text(
              widget.flavor == AppFlavor.guru ? 'Submit Feedback' : 'Mark as Complete',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _appendNotes(String text) {
    setState(() {
      if (_notes.text.isNotEmpty) {
        _notes.text = '${_notes.text.trim()}\n- $text';
      } else {
        _notes.text = '- $text';
      }
    });
  }

  String _ratingText(int val) => switch (val) {
        1 => 'Extremely Disappointed',
        2 => 'Somewhat Dissatisfied',
        3 => 'Good Session',
        4 => 'Great Session!',
        5 => 'Excellent! Perfect Coaching',
        _ => '',
      };

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }
}

class _QuickSuggestionChip extends StatelessWidget {
  const _QuickSuggestionChip({
    required this.label,
    required this.onSelected,
  });

  final String label;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onSelected(label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          '+ $label',
          style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
        ),
      ),
    );
  }
}
