import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'theme.dart';

/// «Versión 1.4.0», pequeña y tenue. Se lee de la app instalada (nunca se escribe a mano).
class AppVersion extends StatelessWidget {
  const AppVersion({super.key});

  static String? _version;
  static Future<String?>? _loading;

  static Future<String?> load() => _loading ??= () async {
        try {
          return _version = (await PackageInfo.fromPlatform()).version;
        } catch (_) {
          return null; // sin dato no se muestra nada
        }
      }();

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
        future: load(),
        initialData: _version,
        builder: (_, s) => Text(
          s.data == null ? '' : 'Versión ${s.data}',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: Marca.suave.withValues(alpha: .75)),
        ),
      );
}
