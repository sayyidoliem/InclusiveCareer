class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.publishableKey});

  static const fromEnvironment = SupabaseConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  final String url;
  final String publishableKey;

  bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  bool get hasPartialConfiguration => url.isEmpty != publishableKey.isEmpty;
}
