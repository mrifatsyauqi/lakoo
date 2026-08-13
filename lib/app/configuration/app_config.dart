import 'environment.dart';

/// Compile-time application configuration.
///
/// Values are read from `--dart-define` (or `--dart-define-from-file`), never
/// hardcoded and never committed as plain secrets to source control --
/// see ARCHITECTURE_LAKOO_v2.0.md SS43 and SECURITY_LAKOO_v2.0.md SS23.
///
/// Example:
/// ```
/// flutter run \
///   --dart-define=APP_ENV=development \
///   --dart-define=API_BASE_URL=http://localhost:8080/api/v1 \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=xxxx
/// ```
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  /// Builds configuration from `--dart-define` values supplied at build/run
  /// time. `API_BASE_URL` falls back to the per-environment default from
  /// API_SPEC_LAKOO_v2.0.md SS3 when not explicitly provided; Supabase
  /// credentials have no default and must always be supplied explicitly.
  factory AppConfig.fromEnvironment() {
    final environment = Environment.fromName(
      const String.fromEnvironment('APP_ENV', defaultValue: 'development'),
    );

    const apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

    return AppConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrlOverride.isNotEmpty
          ? apiBaseUrlOverride
          : _defaultApiBaseUrl(environment),
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  final Environment environment;
  final String apiBaseUrl;
  final String supabaseUrl;
  final String supabaseAnonKey;

  static String _defaultApiBaseUrl(Environment environment) {
    return switch (environment) {
      Environment.production => 'https://api.lakoo.app/api/v1',
      Environment.staging => 'https://staging-api.lakoo.app/api/v1',
      Environment.development => 'http://localhost:8080/api/v1',
    };
  }

  /// Throws a [StateError] with a clear message if required configuration
  /// is missing, instead of failing obscurely deep inside a provider SDK.
  void validateOrThrow() {
    final missing = <String>[
      if (supabaseUrl.isEmpty) 'SUPABASE_URL',
      if (supabaseAnonKey.isEmpty) 'SUPABASE_ANON_KEY',
    ];

    if (missing.isNotEmpty) {
      throw StateError(
        'Missing required configuration: ${missing.join(', ')}. '
        'Pass them via --dart-define (see AppConfig.fromEnvironment doc comment).',
      );
    }
  }
}
