import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common_widgets.dart';
import '../../../providers/auth_providers.dart';
import '../../quests/providers/quests_providers.dart';
import '../../../providers/achievements_providers.dart';

class AdventurerProfileScreen extends ConsumerStatefulWidget {
  const AdventurerProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdventurerProfileScreen> createState() =>
      _AdventurerProfileScreenState();
}

class _AdventurerProfileScreenState
    extends ConsumerState<AdventurerProfileScreen>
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
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('👤 Mon Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettings(context),
          ),
        ],
      ),
      body: userAsync.when(
        data: (user) => user == null
            ? const Center(child: Text('Non connecté'))
            : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildProfileHeader(context, user),
                    const SizedBox(height: 16),
                    _buildTabSection(context, user.id),
                  ],
                ),
              ),
        loading: () => const LoadingWidget(),
        error: (err, stack) => ErrorDisplayWidget(error: err.toString()),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic user) => Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              child: Text(
                (user.email?[0] ?? 'U').toUpperCase(),
                style:
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.email ?? 'Anonyme',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Aventurier Niveau 1',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 16),
            _buildXPBar(),
          ],
        ),
      ),
    );

  Widget _buildXPBar() {
    const currentXP = 250;
    const maxXP = 1000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Expérience'),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: currentXP / maxXP,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 4),
        Text('$currentXP / $maxXP XP'),
      ],
    );
  }

  Widget _buildTabSection(BuildContext context, String userId) => Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Assignées'),
            Tab(text: 'Complétées'),
            Tab(text: 'Réalisations'),
          ],
        ),
        SizedBox(
          height: 300,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAssignedQuestsTab(userId),
              _buildCompletedQuestsTab(userId),
              _buildAchievementsTab(userId),
            ],
          ),
        ),
      ],
    );

  Widget _buildAssignedQuestsTab(String userId) {
    final quests = ref.watch(userAssignedQuestsProvider);

    return quests.when(
      data: (questsList) => questsList.isEmpty
          ? const Center(child: Text('Aucune quête assignée'))
          : ListView.builder(
              itemCount: questsList.length,
              itemBuilder: (context, index) {
                final quest = questsList[index];
                return ListTile(
              title: Text(quest.title ?? 'Sans titre'),
              subtitle: Text('${quest.xpReward} XP'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      // TODO: Mark as complete
                    },
                    child: const Text('Faire'),
                  ),
                );
              },
            ),
      loading: () => const LoadingWidget(),
      error: (err, stack) => ErrorDisplayWidget(error: err.toString()),
    );
  }

  Widget _buildCompletedQuestsTab(String userId) => const Center(
      child: Text('Aucune quête complétée'),
    );

  Widget _buildAchievementsTab(String userId) {
    final achievements = ref.watch(userAchievementsProvider(userId));

    return achievements.when(
      data: (achievementsList) => achievementsList.isEmpty
          ? const Center(child: Text('Aucune réalisation'))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemCount: achievementsList.length,
              itemBuilder: (context, index) => const Card(
                  child: Center(
                    child: Text('🏆'),
                  ),
                ),
            ),
      loading: () => const LoadingWidget(),
      error: (err, stack) => ErrorDisplayWidget(error: err.toString()),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Changer le Mot de Passe'),
              onTap: () {
                Navigator.pop(context);
                _showPasswordChangeDialog(context);
              },
            ),
            ListTile(
              title: const Text('Déconnexion'),
              textColor: Colors.red,
              onTap: () {
                Navigator.pop(context);
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPasswordChangeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer le Mot de Passe'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Ancien mot de passe',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Nouveau mot de passe',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirmer',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mot de passe changé!')),
              );
            },
            child: const Text('Mettre à Jour'),
          ),
        ],
      ),
    );
  }
}
