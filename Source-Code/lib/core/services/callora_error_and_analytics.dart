import 'package:flutter/foundation.dart';

/// Severity levels for Callora privacy-conscious event logs.
enum CalloraLogLevel { info, warning, error }

/// Structured local event record with sensitive values automatically redacted.
class CalloraEventLog {
  const CalloraEventLog({
    required this.id,
    required this.eventName,
    required this.category,
    required this.level,
    required this.timestampLabel,
    this.summary = '',
  });

  final String id;
  final String eventName;
  final String category;
  final CalloraLogLevel level;
  final String timestampLabel;
  final String summary;
}

/// Captured crash/error report stored locally for diagnostics.
class CalloraCrashReport {
  const CalloraCrashReport({
    required this.id,
    required this.message,
    required this.contextLabel,
    required this.stackPreview,
    required this.timestampLabel,
  });

  final String id;
  final String message;
  final String contextLabel;
  final String stackPreview;
  final String timestampLabel;
}

/// Centralized privacy-conscious analytics, event logging, and crash reporter.
class CalloraAnalyticsService extends ChangeNotifier {
  CalloraAnalyticsService({this.analyticsEnabled = true});

  bool analyticsEnabled;
  bool crashReportingEnabled = true;

  final List<CalloraEventLog> _events = [];
  final List<CalloraCrashReport> _crashReports = [];

  List<CalloraEventLog> get events => List.unmodifiable(_events);
  List<CalloraCrashReport> get crashReports => List.unmodifiable(_crashReports);

  /// Redacts emails and phone numbers before persisting any diagnostic string.
  static String sanitize(String raw) {
    var result = raw.replaceAll(
      RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'),
      '[redacted-email]',
    );
    result = result.replaceAll(
      RegExp(r'\+?\d[\d\s\-()]{7,}\d'),
      '[redacted-phone]',
    );
    return result;
  }

  void setAnalyticsEnabled(bool enabled) {
    analyticsEnabled = enabled;
    notifyListeners();
  }

  void setCrashReportingEnabled(bool enabled) {
    crashReportingEnabled = enabled;
    notifyListeners();
  }

  void logEvent(
    String eventName, {
    String category = 'app',
    CalloraLogLevel level = CalloraLogLevel.info,
    String summary = '',
  }) {
    if (!analyticsEnabled && level == CalloraLogLevel.info) return;
    final entry = CalloraEventLog(
      id: 'ev-${DateTime.now().microsecondsSinceEpoch}-${_events.length}',
      eventName: eventName,
      category: category,
      level: level,
      timestampLabel: 'Just now',
      summary: sanitize(summary),
    );
    _events.insert(0, entry);
    if (_events.length > 100) {
      _events.removeLast();
    }
    notifyListeners();
  }

  void recordError(
    Object error,
    StackTrace? stackTrace, {
    String contextLabel = 'unhandled',
  }) {
    final safeMessage = sanitize(error.toString());
    final stackText = stackTrace == null
        ? 'No stack trace captured'
        : stackTrace.toString().split('\n').take(4).join('\n');

    if (crashReportingEnabled) {
      final report = CalloraCrashReport(
        id: 'cr-${DateTime.now().microsecondsSinceEpoch}-${_crashReports.length}',
        message: safeMessage,
        contextLabel: contextLabel,
        stackPreview: sanitize(stackText),
        timestampLabel: 'Just now',
      );
      _crashReports.insert(0, report);
      if (_crashReports.length > 30) {
        _crashReports.removeLast();
      }
    }

    logEvent(
      'error_captured',
      category: 'crash',
      level: CalloraLogLevel.error,
      summary: '$contextLabel: $safeMessage',
    );
  }

  void clearLogs() {
    _events.clear();
    _crashReports.clear();
    notifyListeners();
  }
}
