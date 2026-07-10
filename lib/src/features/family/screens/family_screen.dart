import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  bool _showInviteDialog = false;
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final members = [
      {
        'name': 'You',
        'role': 'Guardian',
        'level': 5,
        'xp': 500,
        'icon': '🧙‍♂️'
      },
      {
        'name': 'Alice',
        'role': 'Adventurer',
        'level': 3,
        'xp': 300,
        'icon': '⚔️'
      },
      {
        'name': 'Bob',
        'role': 'Adventurer',
        'level': 2,
        'xp': 150,
        'icon': '🛡️'
      },
    ];

    final invitations = [
      {
        'email': 'brother@example.com',
        'role': 'Adventurer',
        'status': 'pending',
        'daysLeft': 6
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => setState(() => _showInviteDialog = true),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Family Members Section
          const Text(
            'Family Members',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...members.map((member) => _buildMemberCard(member)).toList(),
          const SizedBox(height: 24),

          // Pending Invitations
          if (invitations.isNotEmpty) ...[
            const Text(
              'Pending Invitations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...invitations
                .map((inv) => _buildInvitationCard(inv))
                .toList(),
            const SizedBox(height: 24),
          ],

          // Family Stats
          _buildFamilyStatsCard(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _showInviteDialog = true),
        child: const Icon(Icons.person_add),
      ),
      bottomSheet: _showInviteDialog
          ? _buildInviteDialog(context)
          : null,
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Text(
          member['icon'] as String,
          style: const TextStyle(fontSize: 28),
        ),
        title: Text(member['name'] as String),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(member['role'] as String),
            Text('Lv.${member['level']} • ${member['xp']} XP'),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () {},
          child: const Text('Profile'),
        ),
      ),
    );
  }

  Widget _buildInvitationCard(Map<String, dynamic> invitation) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.blue.shade50,
      child: ListTile(
        leading: const Icon(Icons.mail_outline),
        title: Text(invitation['email'] as String),
        subtitle: Text(
          'Expires in ${invitation['daysLeft']} days',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Chip(
          label: const Text('Pending'),
          backgroundColor: Colors.orange.shade100,
          labelStyle: TextStyle(color: Colors.orange.shade700),
        ),
      ),
    );
  }

  Widget _buildFamilyStatsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Family Stats',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn('Members', '3'),
                _buildStatColumn('Total XP', '950'),
                _buildStatColumn('Boss Damage', '250'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildInviteDialog(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Invite Family Member',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: 'Enter email address',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() => _showInviteDialog = false);
                    _emailController.clear();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Invitation sent to ${_emailController.text}',
                        ),
                      ),
                    );
                    setState(() => _showInviteDialog = false);
                    _emailController.clear();
                  },
                  child: const Text('Send Invite'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
