import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuestsScreen extends ConsumerWidget {
  const QuestsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
      appBar: AppBar(
        title: const Text('Quêtes'),
      ),
      body: const Center(
        child: Text('Quêtes - Phase 2 Basic'),
      ),
    );
}
