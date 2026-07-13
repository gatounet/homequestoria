import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/common_widgets.dart';
import '../providers/family_providers.dart';

class FamilyMembersScreen extends ConsumerStatefulWidget {

  const FamilyMembersScreen({
    Key? key,
    required this.familyId,
  }) : super(key: key);
  final String familyId;

  @override
  ConsumerState<FamilyMembersScreen> createState() =>
      _FamilyMembersScreenState();
}

class _FamilyMembersScreenState extends ConsumerState<FamilyMembersScreen> {
  @override
  Widget build(BuildContext context) {
    final members = ref.watch(familyMembersProvider(widget.familyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('👥 Membres de la Famille'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _showInviteDialog(context),
          ),
        ],
      ),
      body: members.when(
        data: (membersList) => membersList.isEmpty
            ? EmptyStateWidget(
                emoji: '👥',
                title: 'Aucun Membre',
                subtitle: 'Invitez des membres pour commencer',
                actionLabel: 'Inviter',
                onAction: () => _showInviteDialog(context),
              )
            : ListView.builder(
                itemCount: membersList.length,
                itemBuilder: (context, index) {
                  final member = membersList[index];
                  return _MemberCard(
                    member: member,
                    familyId: widget.familyId,
                  );
                },
              ),
        loading: () => const LoadingWidget(),
        error: (err, stack) => ErrorDisplayWidget(error: err.toString()),
      ),
    );
  }

  void _showInviteDialog(BuildContext context) {
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Inviter un Membre'),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'membre@example.com',
          ),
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
                const SnackBar(content: Text('Invitation envoyée!')),
              );
            },
            child: const Text('Inviter'),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends ConsumerWidget {

  const _MemberCard({
    required this.member,
    required this.familyId,
  });
  final dynamic member;
  final String familyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            (member['username'] ?? 'U')[0].toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(member['username'] ?? 'Anonyme'),
        subtitle: Text(
          (member['role'] ?? 'aventurier').toUpperCase(),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              child: Text('Changer Rôle'),
            ),
            const PopupMenuItem(
              child: Text('Supprimer'),
            ),
          ],
          onSelected: (value) {
            if (value == 'Changer Rôle') {
              // TODO: Implement role change
            } else if (value == 'Supprimer') {
              // TODO: Implement remove member
            }
          },
        ),
      ),
    );
}
