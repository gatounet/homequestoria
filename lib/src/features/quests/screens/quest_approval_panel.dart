import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuestApprovalPanel extends ConsumerStatefulWidget {
  final String questId;
  final String questTitle;

  const QuestApprovalPanel({
    super.key,
    required this.questId,
    required this.questTitle,
  });

  @override
  ConsumerState<QuestApprovalPanel> createState() =>
      _QuestApprovalPanelState();
}

class _QuestApprovalPanelState extends ConsumerState<QuestApprovalPanel> {
  bool _isProcessing = false;
  String _approvalNote = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approve Quest'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quest Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quest: ${widget.questTitle}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text('ID: ${widget.questId}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Approval Note
          TextField(
            decoration: InputDecoration(
              labelText: 'Approval Note',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 3,
            onChanged: (value) => _approvalNote = value,
          ),
          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: _isProcessing ? null : _approveQuest,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _isProcessing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Approve'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: _isProcessing ? null : _rejectQuest,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Reject'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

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
                  'Demo Mode',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This is a simplified version for testing. '
                  'Backend integration coming soon!',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveQuest() async {
    setState(() => _isProcessing = true);

    try {
      // TODO: Implement actual quest approval
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quest approved! (Demo mode)')),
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
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _rejectQuest() async {
    setState(() => _isProcessing = true);

    try {
      // TODO: Implement actual quest rejection
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quest rejected! (Demo mode)')),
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
        setState(() => _isProcessing = false);
      }
    }
  }
}
