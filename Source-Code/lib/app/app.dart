import 'package:material_ui/material_ui.dart';

import '../core/navigation/app_router.dart';
import '../core/navigation/app_routes.dart';
import '../core/theme/callora_accessibility.dart';
import '../core/theme/callora_theme.dart';
import 'app_session_controller.dart';

/// Root Callora application configuring Material 3 themes, accessibility
/// overrides, localization/RTL directionality, and navigation routing.
class CalloraApp extends StatefulWidget {
  const CalloraApp({
    super.key,
    this.controller,
    this.initialRoute = AppRoutes.splash,
  });

  final AppSessionController? controller;
  final String initialRoute;

  @override
  State<CalloraApp> createState() => _CalloraAppState();
}

class _CalloraAppState extends State<CalloraApp> {
  late final AppSessionController _controller;
  late final bool _ownsController;
  late final AppRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppSessionController();
    _router = AppRouter(_controller);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Callora',
          debugShowCheckedModeBanner: false,
          locale: _controller.language.locale,
          themeMode: _controller.themeMode,
          theme: CalloraTheme.build(
            brightness: Brightness.light,
            highContrast: _controller.highContrast,
            largeTouchTargets: _controller.largeTouchTargets,
          ),
          darkTheme: CalloraTheme.build(
            brightness: Brightness.dark,
            highContrast: _controller.highContrast,
            largeTouchTargets: _controller.largeTouchTargets,
          ),
          initialRoute: widget.initialRoute,
          onGenerateInitialRoutes: _router.onGenerateInitialRoutes,
          onGenerateRoute: _router.onGenerateRoute,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return Directionality(
              textDirection: _controller.language.textDirection,
              child: MediaQuery(
                data: media.copyWith(
                  textScaler: CalloraAccessibility.effectiveTextScaler(
                    context,
                    largeTextMode: _controller.largeTextMode,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
        );
      },
    );
  }
}
