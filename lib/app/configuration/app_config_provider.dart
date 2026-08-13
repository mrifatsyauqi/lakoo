import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';

/// Provides the resolved [AppConfig] for the running app.
///
/// Must be overridden in `ProviderScope` during bootstrap with the actual
/// instance built from `--dart-define` values -- see `app/bootstrap`.
/// Left unimplemented here (rather than defaulted) so a missing override is
/// a loud failure instead of a silently wrong environment.
final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError(
      'appConfigProvider must be overridden in ProviderScope at bootstrap.');
});
