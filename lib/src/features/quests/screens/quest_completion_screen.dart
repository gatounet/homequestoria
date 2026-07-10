import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuestCompletionScreen extends ConsumerStatefulWidget {
  final String questId;
  final String questTitle;
  final String memberId;

  const QuestCompletionScreen({
    super.key,
    required this.questId,
    required this.questTitle,
    required this.memberId,
  });

  @override
  ConsumerState<QuestCompletionScreen> createState() =>
      _QuestCompletionScreenState();
}

class _QuestCompletionScreenState extends ConsumerState<QuestCompletionScreen> {
  String _note = '';
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.questTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quest Title
          Text(
            widget.questTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),

          // Note Input
          TextField(
            decoration: InputDecoration(
              labelText: 'Add a note (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 3,
            onChanged: (value) => _note = value,
          ),
          const SizedBox(height: 24),

          // Submit Button
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitQuest,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Complete Quest'),
            ),
          ),
          const SizedBox(height: 16),

          // Info Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quest Summary',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Text('Quest ID: ${widget.questId}'),
                Text('Member ID: ${widget.memberId}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitQuest() async {
    setState(() => _isSubmitting = true);

    try {
      // TODO: Implement actual quest submission
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quest completed! (Demo mode)')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
