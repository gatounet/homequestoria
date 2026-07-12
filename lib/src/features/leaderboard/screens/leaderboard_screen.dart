import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  final String familyId;

  const LeaderboardScreen({
    required this.familyId,
    super.key,
  });

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _sortBy = 'level'; // 'level', 'xp', 'quests'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Family'),
            Tab(text: 'Global'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Family Tab
          _buildFamilyLeaderboard(),
          // Global Tab
          _buildGlobalLeaderboard(),
        ],
      ),
    );
  }

  Widget _buildFamilyLeaderboard() {
    return Column(
      children: [
        // Sort Options
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(label: Text('Level'), value: 'level'),
                    ButtonSegment(label: Text('XP'), value: 'xp'),
                    ButtonSegment(label: Text('Quests'), value: 'quests'),
                  ],
                  selected: {_sortBy},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() => _sortBy = newSelection.first);
                  },
                ),
              ),
            ],
          ),
        ),
        // Leaderboard List
        Expanded(
          child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              return _buildRankingCard(
                rank: index + 1,
                playerName: 'Player ${index + 1}',
                level: 15 - index,
                totalXp: 5000 - (index * 500),
                questsCompleted: 20 - index,
                medal: _getMedal(index + 1),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGlobalLeaderboard() {
    return Column(
      children: [
        // Sort Options
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(label: Text('Level'), value: 'level'),
                    ButtonSegment(label: Text('XP'), value: 'xp'),
                    ButtonSegment(label: Text('Quests'), value: 'quests'),
                  ],
                  selected: {_sortBy},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() => _sortBy = newSelection.first);
                  },
                ),
              ),
            ],
          ),
        ),
        // Global Leaderboard List
        Expanded(
          child: ListView.builder(
            itemCount: 50,
            itemBuilder: (context, index) {
              return _buildRankingCard(
                rank: index + 1,
                playerName: 'Global Player ${index + 1}',
                level: 50 - index,
                totalXp: 50000 - (index * 1000),
                questsCompleted: 100 - index,
                medal: _getMedal(index + 1),
                family: 'Family ${(index % 5) + 1}',
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRankingCard({
    required int rank,
    required String playerName,
    required int level,
    required int totalXp,
    required int questsCompleted,
    required String medal,
    String? family,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: ListTile(
          leading: Container(
            width: 50,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Center(
              child: Text(
                medal,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          title: Row(
            children: [
              Text(
                '#$rank',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(playerName),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text('Level $level • $totalXp XP'),
              Text('$questsCompleted quests completed'),
              if (family != null)
                Text(
                  family,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '⭐ ${50 - rank}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMedal(int rank) {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '⭐';
    }
  }
}
