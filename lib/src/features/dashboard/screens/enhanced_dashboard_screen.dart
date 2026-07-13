import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common_widgets.dart';
import '../../../providers/auth_providers.dart';
import '../../quests/providers/quests_providers.dart';
import '../../family/providers/family_providers.dart';

class EnhancedDashboardScreen extends ConsumerStatefulWidget {
  final String familyId;

  const EnhancedDashboardScreen({
    Key? key,
    required this.familyId,
  }) : super(key: key);

  @override
  ConsumerState<EnhancedDashboardScreen> createState() =>
      _EnhancedDashboardScreenState();
}

class _EnhancedDashboardScreenState
    extends ConsumerState<EnhancedDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final quests = ref.watch(familyQuestsProvider(widget.familyId));
    final domains = ref.watch(familyDomainsProvider(widget.familyId));
    final members = ref.watch(familyMembersProvider(widget.familyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏰 Tableau de Bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              currentUser.when(
                data: (user) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenue! 👋',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Prêt pour une nouvelle aventure?',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                loading: () => const LoadingWidget(),
                error: (err, stack) =>
                    ErrorDisplayWidget(error: err.toString()),
              ),
              const SizedBox(height: 24),

              // Quick stats
              Text(
                '📊 Statistiques Rapides',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              quests.when(
                data: (questsList) =>
                    _buildQuickStats(context, questsList),
                loading: () => const LoadingWidget(),
                error: (err, stack) =>
                    ErrorDisplayWidget(error: err.toString()),
              ),
              const SizedBox(height: 24),

              // Domains section
              Text(
                '🏛️ Domaines',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              domains.when(
                data: (domainsList) => _buildDomainsList(context, domainsList),
                loading: () => const LoadingWidget(),
                error: (err, stack) =>
                    ErrorDisplayWidget(error: err.toString()),
              ),
              const SizedBox(height: 24),

              // Members section
              Text(
                '👥 Membres de la Famille',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              members.when(
                data: (membersList) => _buildMembersList(context, membersList),
                loading: () => const LoadingWidget(),
                error: (err, stack) =>
                    ErrorDisplayWidget(error: err.toString()),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/quests/${widget.familyId}'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, List questsList) {
    return Wrap(
      spacing: 12,
      children: [
        StatBadge(
          label: 'Quêtes',
          value: '${questsList.length}',
          icon: '⚔️',
          backgroundColor: Colors.blue.shade100,
        ),
        StatBadge(
          label: 'Complétées',
          value: '0',
          icon: '✅',
          backgroundColor: Colors.green.shade100,
        ),
      ],
    );
  }

  Widget _buildDomainsList(BuildContext context, List domainsList) {
    if (domainsList.isEmpty) {
      return EmptyStateWidget(
        emoji: '🏛️',
        title: 'Aucun Domaine',
        subtitle: 'Créez un domaine pour commencer',
      );
    }

    return Column(
      children: domainsList.map((domain) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Text(
              domain['icon'] ?? '🏛️',
              style: const TextStyle(fontSize: 24),
            ),
            title: Text(domain['name'] ?? 'Sans titre'),
            subtitle: Text(domain['description'] ?? ''),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMembersList(BuildContext context, List membersList) {
    if (membersList.isEmpty) {
      return const Text('Aucun membre');
    }

    return Column(
      children: membersList.take(3).map((member) {
        return ListTile(
          title: Text('${member['username']}'),
          subtitle: Text('${member['role']}'),
          leading: CircleAvatar(child: Text('${member['username']?[0]}')),
        );
      }).toList(),
    );
  }
}