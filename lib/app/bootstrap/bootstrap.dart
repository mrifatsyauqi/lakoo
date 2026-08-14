import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/logging/app_logger.dart';
import '../../features/auth/data/secure_supabase_local_storage.dart';
import '../configuration/app_config.dart';
import '../configuration/app_config_provider.dart';
import '../laqoo_app.dart';

/// Application entry point shared by all `main_*.dart` variants.
///
/// Responsible only for startup: environment resolution, provider
/// composition, and global error handling -- business logic must not live
/// here (ARCHITECTURE_LAQOO_v2.0.md SS5).
Future<void> bootstrap() async {
  final logger = AppLogger();

  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      final config = AppConfig.fromEnvironment();
      logger.info('Starting Laqoo',
          data: {'environment': config.environment.name});

      await _initializeBackend(config, logger);

      FlutterError.onError = (details) {
        logger.error('Uncaught Flutter error',
            error: details.exception, stackTrace: details.stack);
      };

      runApp(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(config),
          ],
          child: const LaqooApp(),
        ),
      );
    },
    (error, stackTrace) {
      logger.error('Uncaught zone error', error: error, stackTrace: stackTrace);
    },
  );
}

/// Initializes the Supabase client if credentials are configured.
///
/// Missing credentials do not crash the app in non-production environments
/// -- auth-dependent features simply surface an [AppError] when used, per
/// the loading/empty/error UI contract, rather than the app failing to boot.
Future<void> _initializeBackend(AppConfig config, AppLogger logger) async {
  try {
    config.validateOrThrow();
  } on StateError catch (e) {
    if (config.environment.isProduction) rethrow;
    logger.warn(
        'Backend not configured -- auth/data features will be unavailable',
        data: e.message);
    return;
  }

  await Supabase.initialize(
    url: config.supabaseUrl,
    // supabase_flutter renamed anonKey -> publishableKey; same credential.
    publishableKey: config.supabaseAnonKey,
    debug: !config.environment.isProduction && kDebugMode,
    // Default supabase_flutter session persistence uses plain
    // SharedPreferences -- override with secure storage so the session
    // (which embeds the access/refresh token) never touches unencrypted
    // storage (SECURITY_LAQOO_v2.0.md SS24).
    authOptions:
        FlutterAuthClientOptions(localStorage: SecureSupabaseLocalStorage()),
  );
}
