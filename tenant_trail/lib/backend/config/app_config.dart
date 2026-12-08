enum BackendMode { mock, cloud }

class AppConfig {
  const AppConfig({
    required this.mode,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  factory AppConfig.fromEnvironment() {
    const rawMode = String.fromEnvironment(
      'BACKEND_MODE',
      defaultValue: 'mock',
    );
    const url = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    const anonKey = String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: '',
    );

    final mode = switch (rawMode.trim().toLowerCase()) {
      'cloud' => BackendMode.cloud,
      'mock' || '' => BackendMode.mock,
      _ => throw StateError(
        'Unsupported BACKEND_MODE "$rawMode". Expected "mock" or "cloud".',
      ),
    };

    return AppConfig(
      mode: mode,
      supabaseUrl: url.trim(),
      supabaseAnonKey: anonKey.trim(),
    );
  }

  final BackendMode mode;
  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get isMock => mode == BackendMode.mock;
  bool get isCloud => mode == BackendMode.cloud;
  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  void validateCloudConfig() {
    if (!isCloud) return;
    if (!hasSupabaseConfig) {
      throw StateError(
        'Cloud backend mode requires SUPABASE_URL and SUPABASE_ANON_KEY via --dart-define.',
      );
    }
  }
}
