enum BackendMode { mock, cloud }

class AppConfig {
  const AppConfig({
    required this.mode,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    this.googleWebClientId = '',
    this.googleIosClientId = '',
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
    const googleWebClientId = String.fromEnvironment(
      'GOOGLE_WEB_CLIENT_ID',
      defaultValue: '',
    );
    const googleIosClientId = String.fromEnvironment(
      'GOOGLE_IOS_CLIENT_ID',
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
      googleWebClientId: googleWebClientId.trim(),
      googleIosClientId: googleIosClientId.trim(),
    );
  }

  final BackendMode mode;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String googleWebClientId;
  final String googleIosClientId;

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
