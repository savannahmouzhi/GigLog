import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'state/giglog_scope.dart';
import 'state/giglog_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF07070A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const GigLogApp());
}

class GigLogApp extends StatefulWidget {
  const GigLogApp({super.key, this.home, this.state});

  /// Optional override for focused widget tests.
  final Widget? home;

  /// Optional injected state for tests or repository configuration.
  final GigLogState? state;

  @override
  State<GigLogApp> createState() => _GigLogAppState();
}

class _GigLogAppState extends State<GigLogApp> {
  late final GigLogState _state;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? GigLogState();
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GigLogScope(
      state: _state,
      child: MaterialApp(
        title: 'GigLog',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: widget.home ?? const SplashScreen(),
      ),
    );
  }
}
