import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_logger.dart';

/// Singleton [AppLogger] instance shared across the app.
final appLoggerProvider = Provider<AppLogger>((ref) => AppLogger());
