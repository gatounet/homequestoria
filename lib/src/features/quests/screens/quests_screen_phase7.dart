import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common_widgets.dart';
import '../providers/quests_providers.dart';

class QuestsScreenPhase7 extends ConsumerStatefulWidget {

  const QuestsScreenPhase7({
    Key? key,
    required this.familyId,
  }) : super(key: key);
  final String familyId;

  @override
  ConsumerState<QuestsScreenPhase7> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends ConsumerState<QuestsScreenPhase7>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quests = ref.watch(familyQuestsProvider(widget.familyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('⚔️ Quêtes'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Toutes'),
            Tab(text: 'En cours'),
            Tab(text: 'Complétées'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateQuestDialog(context),
          ),
        ],
      ),
      body: quests.when(
        data: (questsList) => TabBarView(
          controller: _tabController,
          children: [
            _buildQuestsList(context, questsList, null),
            _buildQuestsList(context, questsList, 'in_progress'),
            _buildQuestsList(context, questsList, 'completed'),
          ],
        ),
        loading: () => const LoadingWidget(),
        error: (err, stack) => ErrorDisplayWidget(error: err.toString()),
      ),
    );
  }

  Widget _buildQuestsList(BuildContext context, List questsList, String? filter) {
    final filtered = filter == null
        ? questsList
        : questsList.where((q) => q['status'] == filter).toList();

    if (filtered.isEmpty) {
      return EmptyStateWidget(
        emoji: '⚔️',
        title: 'Aucune Quête',
        subtitle: 'Créez votre première quête!',
      );
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final quest = filtered[index];
        return _QuestCard(
          quest: quest,
          familyId: widget.familyId,
          onTap: () => _showQuestDetails(context, quest),
        );
      },
    );
  }

  void _showCreateQuestDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final xpController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer une Quête'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Titre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: xpController,
                decoration: const InputDecoration(labelText: 'Récompense XP'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _showQuestDetails(BuildContext context, dynamic quest) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              quest['title'] ?? 'Sans titre',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(quest['description'] ?? ''),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Récompense: ${quest['xp_reward']} XP'),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Accepter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestCard extends ConsumerWidget {

  const _QuestCard({
    required this.quest,
    required this.familyId,
    required this.onTap,
  });
  final dynamic quest;
  final String familyId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text(quest['title'] ?? 'Sans titre'),
        subtitle: Text('${quest['xp_reward']} XP'),
        trailing: _buildStatusBadge(quest['status']),
        onTap: onTap,
      ),
    );

  Widget _buildStatusBadge(String? status) {
    final colors = {
      'pending': Colors.grey,
      'in_progress': Colors.blue,
      'completed': Colors.green,
    };
    final color = colors[status] ?? Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status ?? 'Unknown',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
