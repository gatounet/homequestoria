import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/kingdom_providers.dart';
import '../domain_management_service.dart';

// ============================================================================
// EDIT DOMAIN DIALOG
// ============================================================================

void showEditDomainDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> domain,
) {
  final nameController = TextEditingController(text: domain['name'] as String?);
  final descriptionController =
      TextEditingController(text: domain['description'] as String?);
  var selectedIcon = domain['icon'] as String? ?? '🌳';
  var levelRequirement = domain['level_requirement'] as int? ?? 1;
  var mercenaryAccess = domain['mercenary_access'] as bool? ?? true;

  final regions = [
    {'name': 'Forest', 'icon': '🌳', 'id': 'forest'},
    {'name': 'Castle', 'icon': '🏰', 'id': 'castle'},
    {'name': 'Tavern', 'icon': '🍺', 'id': 'tavern'},
    {'name': 'Mountain', 'icon': '⛰️', 'id': 'mountain'},
    {'name': 'Cave', 'icon': '🏔️', 'id': 'cave'},
    {'name': 'Coast', 'icon': '🌊', 'id': 'coast'},
    {'name': 'Desert', 'icon': '🏜️', 'id': 'desert'},
    {'name': 'Woods', 'icon': '🌲', 'id': 'woods'},
  ];

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('✏️ Edit Domain'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Icon', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: regions.map((region) {
                  final isSelected = region['icon'] == selectedIcon;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedIcon = (region['icon'] as String)!);
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color:
                            isSelected ? Colors.blue : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          region['icon']! as String,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Domain Name',
                  prefixIcon: const Icon(Icons.edit),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Minimum Level:'),
                  const SizedBox(width: 16),
                  DropdownButton<int>(
                    value: levelRequirement,
                    items: List.generate(
                      10,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('Level ${i + 1}'),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => levelRequirement = value);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: mercenaryAccess,
                onChanged: (value) {
                  setState(() => mercenaryAccess = value ?? true);
                },
                title: const Text('Allow Mercenary Access'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              try {
                final service = DomainManagementService();
                await service.updateDomain(domain['id'] as String, {
                  'name': nameController.text,
                  'description': descriptionController.text,
                  'icon': selectedIcon,
                  'level_requirement': levelRequirement,
                  'mercenary_access': mercenaryAccess,
                });

                if (context.mounted) {
                  Navigator.pop(context);
                  ref.invalidate(domainsStreamProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('✅ Domain "${nameController.text}" updated!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    ),
  );
}

// ============================================================================
// DELETE DOMAIN DIALOG
// ============================================================================

void showDeleteDomainDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> domain,
) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('🗑️ Delete Domain'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Are you sure you want to delete "${domain['name']}"?'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '⚠️ This will delete all quests in this domain!',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            try {
              final service = DomainManagementService();
              await service.deleteDomain(domain['id'] as String);

              if (context.mounted) {
                Navigator.pop(context);
                ref.invalidate(domainsStreamProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✅ Domain "${domain['name']}" deleted!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                );
              }
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
