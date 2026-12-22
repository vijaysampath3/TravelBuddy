/// Reads Supabase configuration at compile time from `supabase/.env`.
///
/// Run or build with:
///   flutter run --dart-define-from-file=firebase/.env --dart-define-from-file=supabase/.env
///
/// No Supabase keys are hardcoded in Dart source files.
class SupabaseEnvConfig {
  SupabaseEnvConfig._();

  static const String _viteUrl = String.fromEnvironment('VITE_SUPABASE_URL');
  static const String _plainUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _viteAnonKey =
      String.fromEnvironment('VITE_SUPABASE_ANON_KEY');
  static const String _plainAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get url {
    final raw = _viteUrl.isNotEmpty ? _viteUrl : _plainUrl;
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  static String get anonKey =>
      _viteAnonKey.isNotEmpty ? _viteAnonKey : _plainAnonKey;

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
