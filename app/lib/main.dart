import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'app_version.dart';
import 'background.dart';
import 'models.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';
import 'update_notice.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  AppVersion.load(); // para que ya esté lista al abrir el menú
  await SplashScreen.preload();
  runApp(const NeoestadoApp());
}

class NeoestadoApp extends StatelessWidget {
  const NeoestadoApp({super.key});

  static final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEOESTADO',
      debugShowCheckedModeBanner: false,
      theme: neoestadoTheme(),
      navigatorKey: _navigator,
      builder: (_, child) => UpdateNotice(navigatorKey: _navigator, child: child!),
      home: const Gate(),
    );
  }
}

/// Decide la primera pantalla: con sesión guardada va directo a los resultados.
class Gate extends StatefulWidget {
  const Gate({super.key});

  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  Account? _account;
  bool _loading = true;
  String? _error; // hay sesión guardada pero no se pudo comprobar (p. ej. sin internet)

  @override
  void initState() {
    super.initState();
    final still = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    _start(intro: still ? Duration.zero : SplashScreen.intro);
  }

  /// [intro]: lo mínimo que se ve el logo al abrir; corre a la vez que la carga, no se suma.
  Future<void> _start({Duration intro = Duration.zero}) async {
    final shown = Future<void>.delayed(intro);
    if (await Api.instance.token() != null) {
      try {
        _account = await Api.instance.me();
      } on ApiException catch (e) {
        if (!e.unauthorized) _error = e.message;
      }
    }
    await shown;
    if (mounted) setState(() => _loading = false);
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _start();
  }

  void _loggedIn(Account a) => setState(() => _account = a);

  Future<void> _logout() async {
    await Notifier.disable();
    await Api.instance.logout();
    setState(() => _account = null);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Colors.white, // sin esto el fundido deja ver el negro de atrás
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          child: _loading ? const SplashScreen() : KeyedSubtree(key: const ValueKey('app'), child: _screen()),
        ),
      );

  Widget _screen() {
    if (_error case final error?) return _NoConnection(message: error, onRetry: _retry);
    final a = _account;
    if (a == null) return LoginScreen(onLoggedIn: _loggedIn);
    return HomeScreen(account: a, onLogout: _logout);
  }
}

/// Su sesión sigue guardada: no se le pide entrar de nuevo, solo reintentar.
class _NoConnection extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _NoConnection({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.cloud_off, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.tonal(onPressed: onRetry, child: const Text('Reintentar')),
            ]),
          ),
        ),
      );
}
