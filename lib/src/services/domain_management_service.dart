import 'package:supabase_flutter/supabase_flutter.dart';

class DomainManagementService {
  final supabase = Supabase.instance.client;

  // ============================================================================
  // UPDATE DOMAIN
  // ============================================================================

  Future<void> updateDomain(String domainId, Map<String, dynamic> updates) async {
    try {
      print('🔵 Updating domain: $domainId');

      await supabase
          .from('domains')
          .update({
            ...updates,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', domainId);

      print('✅ Domain updated successfully');
    } catch (e) {
      print('❌ Error updating domain: $e');
      rethrow;
    }
  }

  // ============================================================================
  // DELETE DOMAIN
  // ============================================================================

  Future<void> deleteDomain(String domainId) async {
    try {
      print('🔵 Deleting domain: $domainId');

      // Delete all quests in this domain first
      await supabase
          .from('quests')
          .delete()
          .eq('domain_id', domainId);

      // Delete the domain
      await supabase
          .from('domains')
          .delete()
          .eq('id', domainId);

      print('✅ Domain deleted successfully');
    } catch (e) {
      print('❌ Error deleting domain: $e');
      rethrow;
    }
  }

  // ============================================================================
  // GET DOMAIN DETAILS
  // ============================================================================

  Future<Map<String, dynamic>?> getDomainDetails(String domainId) async {
    try {
      final response = await supabase
          .from('domains')
          .select()
          .eq('id', domainId)
          .single();

      return response;
    } catch (e) {
      print('❌ Error getting domain details: $e');
      return null;
    }
  }

  // ============================================================================
  // COUNT QUESTS IN DOMAIN
  // ============================================================================

  Future<int> countQuestsInDomain(String domainId) async {
    try {
      final response = await supabase
          .from('quests')
          .select('id', const FetchOptions(count: CountOption.exact))
          .eq('domain_id', domainId);

      return response.length;
    } catch (e) {
      print('❌ Error counting quests: $e');
      return 0;
    }
  }
}
