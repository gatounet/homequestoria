import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FamilyChronicleWidget extends StatelessWidget {
  final List<Map<String, dynamic>> events;
  final bool isLoading;

  const FamilyChronicleWidget({
    required this.events,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Text(
                '📜 Family Chronicle',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Events
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                children: [
                  const Text(
                    '✨',
                    style: TextStyle(fontSize: 40),
                  ),
                  const SizedBox(height: 8),
                  const Text('No events yet'),
                  const SizedBox(height: 4),
                  Text(
                    'Complete quests and level up to see events here!',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return _buildChronicleEvent(context, event);
            },
          ),
      ],
    );
  }

  Widget _buildChronicleEvent(
    BuildContext context,
    Map<String, dynamic> event,
  ) {
    final eventType = event['event_type'] as String?;
    final title = event['title'] as String?;
    final description = event['description'] as String?;
    final createdAt = event['created_at'] as String?;
    final metadata = event['metadata'] as Map<String, dynamic>?;

    // Get icon and color based on event type
    final (icon, color) = _getEventIconAndColor(eventType);

    // Format time
    final timeAgo = _getTimeAgo(createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: ListTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          title: Text(
            title ?? 'Event',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              if (description != null)
                Text(
                  description,
                  style: const TextStyle(fontSize: 12),
                ),
              const SizedBox(height: 4),
              Text(
                timeAgo,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _formatEventType(eventType),
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Get icon and color based on event type
  (String, Color) _getEventIconAndColor(String? eventType) {
    switch (eventType) {
      case 'quest_completed':
        return ('✅', Colors.green);
      case 'level_up':
        return ('🎉', Colors.amber);
      case 'achievement':
        return ('🏆', Colors.purple);
      case 'boss_defeated':
        return ('💥', Colors.red);
      case 'boss_added':
        return ('👹', Colors.orange);
      case 'quest_added':
        return ('📋', Colors.blue);
      case 'skill_upgraded':
        return ('⬆️', Colors.indigo);
      default:
        return ('⭐', Colors.grey);
    }
  }

  /// Format event type for display
  String _formatEventType(String? eventType) {
    switch (eventType) {
      case 'quest_completed':
        return 'Quest';
      case 'level_up':
        return 'Level';
      case 'achievement':
        return 'Achievement';
      case 'boss_defeated':
        return 'Boss';
      case 'boss_added':
        return 'Boss';
      case 'quest_added':
        return 'Quest';
      case 'skill_upgraded':
        return 'Skill';
      default:
        return 'Event';
    }
  }

  /// Get time ago string
  String _getTimeAgo(String? createdAt) {
    if (createdAt == null) return '';

    try {
      final datetime = DateTime.parse(createdAt);
      final now = DateTime.now();
      final difference = now.difference(datetime);

      if (difference.inSeconds < 60) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('MMM d').format(datetime);
      }
    } catch (e) {
      return '';
    }
  }
}
