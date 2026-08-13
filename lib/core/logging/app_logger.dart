import 'package:logger/logger.dart';

/// Structured logging facade used across the app.
///
/// Levels follow ARCHITECTURE_LAKOO_v2.0.md SS39: DEBUG / INFO / WARN / ERROR.
///
/// SECURITY: never call these methods with passwords, OTPs, access/refresh
/// tokens, API secrets, payment secrets, or full customer payloads --
/// see SECURITY_LAKOO_v2.0.md SS25 and DEVELOPMENT_RULES_LAKOO_v2.0.md SS35.
/// Callers are responsible for redacting sensitive fields before logging;
/// this facade does not attempt to guess which fields are sensitive.
class AppLogger {
  AppLogger({Logger? logger})
      : _logger = logger ??
            Logger(
              printer: PrettyPrinter(
                methodCount: 0,
                errorMethodCount: 5,
                colors: false,
                printEmojis: false,
                dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
              ),
            );

  final Logger _logger;

  void debug(String message, {Object? data}) {
    _logger.d(_withData(message, data));
  }

  void info(String message, {Object? data}) {
    _logger.i(_withData(message, data));
  }

  void warn(String message, {Object? data, Object? error}) {
    _logger.w(_withData(message, data), error: error);
  }

  void error(String message,
      {Object? error, StackTrace? stackTrace, Object? data}) {
    _logger.e(_withData(message, data), error: error, stackTrace: stackTrace);
  }

  String _withData(String message, Object? data) {
    if (data == null) return message;
    return '$message | $data';
  }
}
