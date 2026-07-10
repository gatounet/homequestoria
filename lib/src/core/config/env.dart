// Environment configuration loaded from .env file

const String supabaseUrlKey = 'SUPABASE_URL';
const String supabaseAnonKeyKey = 'SUPABASE_ANON_KEY';
const String fcmProjectIdKey = 'FCM_PROJECT_ID';
const String appEnvKey = 'APP_ENV';

/// Environment configuration
/// Load from .env file using flutter_dotenv or similar
class Env {
  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    supabaseUrlKey,
    defaultValue: 'https://dev-xxxxx.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    supabaseAnonKeyKey,
    defaultValue: 'eyJxxxxxxxxx',
  );

  // Firebase Configuration
  static const String fcmProjectId = String.fromEnvironment(
    fcmProjectIdKey,
    defaultValue: 'homequestoria-dev',
  );

  // Environment
  static const String appEnv = String.fromEnvironment(
    appEnvKey,
    defaultValue: 'development',
  );

  static bool get isDevelopment => appEnv == 'development';
  static bool get isProduction => appEnv == 'production';
  static bool get isStaging => appEnv == 'staging';

  /// Validate that all required env vars are set
  static void validateConfig() {
    if (supabaseUrl.contains('xxxxx') || supabaseUrl.isEmpty) {
      throw Exception('SUPABASE_URL not configured in .env file');
    }
    if (supabaseAnonKey.contains('xxxxx') || supabaseAnonKey.isEmpty) {
      throw Exception('SUPABASE_ANON_KEY not configured in .env file');
    }
  }
}
