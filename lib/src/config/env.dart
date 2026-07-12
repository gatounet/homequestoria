/// Environment configuration for Homequestoria
class Env {
  /// Supabase URL
  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://pzqtmnhrqhboxsbipdps.supabase.co');

  /// Supabase Anonymous Key
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_esYks16vp0G014Rm0n9WSQ_s5jBSXo0',
  );

  /// Firebase Project ID
  static const String firebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'your-project-id');

  /// App Environment
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  /// Is Production
  static bool get isProduction => appEnv == 'production';

  /// Is Development
  static bool get isDevelopment => appEnv == 'development';
}
