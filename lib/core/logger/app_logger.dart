import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// One place for logs. Prints only while developing.
///
/// To send logs somewhere else (Crashlytics, Sentry…), change this file.
abstract final class AppLogger {
  static void debug(String message, [String tag = 'app']) =>
      _log('🐛', message, tag);

  static void info(String message, [String tag = 'app']) =>
      _log('ℹ️', message, tag);

  static void warning(String message, [String tag = 'app']) =>
      _log('⚠️', message, tag);

  static void error(
    String message, {
    Object? error,
    StackTrace? stack,
    String tag = 'app',
  }) {
    if (!kDebugMode) return;
    developer.log(
      '❌ $message',
      name: tag,
      error: error,
      stackTrace: stack,
      level: 1000,
    );
  }

  static void _log(String icon, String message, String tag) {
    if (!kDebugMode) return;
    developer.log('$icon $message', name: tag);
  }
}
