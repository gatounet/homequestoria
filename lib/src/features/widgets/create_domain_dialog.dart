import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/kingdom_providers.dart';

/// Show dialog to create a domain
void showCreateDomainDialog(BuildContext context, WidgetRef ref) {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  var selectedIcon = '🌳';
  var selectedRegion = 'forest';
  var levelRequirement = 1;
  var mercenaryAccess = true;

  final icons = {
    '🌳': 'forest',
    '🏰': 'castle',
    '🍺': 'tavern',
    '⛰️': 'mountain',
    '🏔️': 'cave',
    '🌊': 'coast',
    '🏜️': 'desert',
    '🌲': 'woods',
  };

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
        title: const Text('🗺️ Create Domain'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Region Selector
              const Text(
                'Select Region Type',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: regions.map((region) {
                  final isSelected = region['id'] == selectedRegion;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedRegion = (region['id'] as String)!;
                        selectedIcon = (region['icon'] as String)!;
                      });
                    },
                    child: Container(
                      width: 70,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            region['icon']! as String,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (region['name']! as String).toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Domain Name
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Domain Name',
                  hintText: 'e.g. Deep Forest',
                  prefixIcon: const Icon(Icons.edit),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe this domain...',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Level Requirement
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

              // Mercenary Access Toggle
              CheckboxListTile(
                value: mercenaryAccess,
                onChanged: (value) {
                  setState(() => mercenaryAccess = value ?? true);
                },
                title: const Text('Allow Mercenary Access'),
                subtitle: const Text('Mercenaries can accept invites to this domain'),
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
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a domain name'),
                  ),
                );
                return;
              }

              try {
                // Create domain - ONLY ONCE
                print('🔵 Creating domain: ${nameController.text}');
                
                await ref.read(
                  createDomainProvider({
                    'name': nameController.text,
                    'description': descriptionController.text,
                    'icon': selectedIcon,
                    'regionType': selectedRegion,
                    'levelRequirement': levelRequirement,
                    'mercenaryAccess': mercenaryAccess,
                  }).future,
                );

                print('✅ Domain created successfully');

                if (context.mounted) {
                  // Close dialog FIRST
                  Navigator.pop(context);
                  
                  // Then show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Domain "${nameController.text}" created!',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  
                  // Finally invalidate (don't call refresh twice)
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (context.mounted) {
                      ref.invalidate(domainsStreamProvider);
                    }
                  });
                }
              } catch (e) {
                print('❌ Error creating domain: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Create Domain'),
          ),
        ],
      ),
    ),
  );
}