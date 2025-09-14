import 'package:flutter/foundation.dart';

/// Production-ready logging utility
class Logger {
  static const String _tag = 'QuoteVibe';

  /// Log info message
  static void info(String message, [String? tag]) {
    if (kDebugMode) {
      debugPrint('[$_tag${tag != null ? ':$tag' : ''}] INFO: $message');
    }
    // In production, send to analytics/crash reporting
    // FirebaseCrashlytics.instance.log(message);
  }

  /// Log warning message
  static void warning(String message, [String? tag]) {
    if (kDebugMode) {
      debugPrint('[$_tag${tag != null ? ':$tag' : ''}] WARNING: $message');
    }
    // In production, send to analytics/crash reporting
    // FirebaseCrashlytics.instance.log('WARNING: $message');
  }

  /// Log error message
  static void error(String message, [dynamic error, StackTrace? stackTrace, String? tag]) {
    if (kDebugMode) {
      debugPrint('[$_tag${tag != null ? ':$tag' : ''}] ERROR: $message');
      if (error != null) debugPrint('Error: $error');
      if (stackTrace != null) debugPrint('StackTrace: $stackTrace');
    }

    // In production, send to crash reporting
    // if (error != null && stackTrace != null) {
    //   FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: message);
    // } else {
    //   FirebaseCrashlytics.instance.log('ERROR: $message');
    // }
  }

  /// Log network events
  static void network(String endpoint, String method, int? statusCode, [String? error]) {
    final status = statusCode != null ? statusCode.toString() : 'FAILED';
    final errorMsg = error != null ? ' - $error' : '';
    info('$method $endpoint -> $status$errorMsg', 'Network');
  }

  /// Log user actions
  static void userAction(String action, [Map<String, dynamic>? parameters]) {
    final params = parameters != null ? ' ${parameters.toString()}' : '';
    info('User: $action$params', 'UserAction');
  }

  /// Log performance events
  static void performance(String event, Duration duration, [Map<String, dynamic>? data]) {
    final additionalData = data != null ? ' ${data.toString()}' : '';
    info('Performance: $event took ${duration.inMilliseconds}ms$additionalData', 'Performance');
  }
}