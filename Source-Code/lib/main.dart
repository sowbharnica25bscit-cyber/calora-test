import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_session_controller.dart';
import 'core/services/callora_error_and_analytics.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final analytics = CalloraAnalyticsService();
  final controller = AppSessionController(analyticsService: analytics);

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    analytics.recordError(
      details.exception,
      details.stack,
      contextLabel: 'flutter_framework',
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    analytics.recordError(error, stack, contextLabel: 'platform_dispatcher');
    return true;
  };

  runZonedGuarded(
    () {
      analytics.logEvent('app_started', category: 'lifecycle');
      runApp(CalloraApp(controller: controller));
    },
    (error, stack) {
      analytics.recordError(error, stack, contextLabel: 'zoned_guard');
    },
  );
}
