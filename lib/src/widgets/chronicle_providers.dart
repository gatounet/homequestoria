import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/chronicle_service.dart';


// Chronicle service provider
final chronicleServiceProvider = Provider<ChronicleService>((ref) => ChronicleService());

// Get recent family chronicle events
final familyChronicleProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>(
  (ref, familyId) {
    final chronicleService = ref.watch(chronicleServiceProvider);
    return chronicleService.streamFamilyChronicle(familyId);
  },
);

// Specific chronicle fetch (for initial load)
final chronicleFutureProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, familyId) async {
    final chronicleService = ref.watch(chronicleServiceProvider);
    return chronicleService.getFamilyChronicle(familyId);
  },
);
