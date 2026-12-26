// Capturas de la ficha de Google Play: pantallas reales de la app dentro de un marco con título.
// Los avisos son públicos (SEACE y SERVIR) y están en capturas_avisos.json; sin clientes ni UNIQ.
//
//   flutter test --update-goldens --dart-define=API_URL=http://127.0.0.1:18233 tool/capturas_test.dart
//
// Deja las imágenes de 1080x1920 en play-store/capturas-nuevas; antes de subirlas, quítales la transparencia (Google pide
// PNG de 24 bits). Google recomienda títulos sin precios ni «gratis». Los avisos vencen: renuévalos para «por cerrar».
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoestado/models.dart';
import 'package:neoestado/screens/home_screen.dart';
import 'package:neoestado/screens/login_screen.dart';
import 'package:neoestado/screens/preferences_screen.dart';
import 'package:neoestado/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fuentes = 'D:/dev/flutter/bin/cache/artifacts/material_fonts';

final _cuenta = {
  'name': 'Cuenta de ejemplo',
  'emails': ['ejemplo@gmail.com'],
  'paid_until': DateTime.now().add(const Duration(days: 90)).toIso8601String(),
  'days_left': 90,
  'status': 'ok',
  'active': true,
  'limits': {'keywords': 10, 'regions': 5, 'entities': 5, 'job_keywords': 5, 'job_regions': 5},
  'preferences': {
    'purchases': {
      'enabled': true,
      'keywords': ['mantenimiento', 'limpieza', 'cemento', 'computadora'],
      'regions': ['CUSCO', 'APURIMAC', 'LIMA'],
      'entities': ['SEDACUSCO'],
    },
    'jobs': {
      'enabled': true,
      'keywords': ['contador', 'programador'],
      'regions': ['LIMA'],
    },
  },
};

ThemeData _tema() {
  final t = neoestadoTheme();
  // en el celular la letra por defecto es Roboto; en las pruebas hay que nombrarla
  return t.copyWith(
    appBarTheme: t.appBarTheme.copyWith(titleTextStyle: t.appBarTheme.titleTextStyle!.copyWith(fontFamily: 'Roboto')),
    chipTheme: t.chipTheme.copyWith(labelStyle: t.chipTheme.labelStyle!.copyWith(fontFamily: 'Roboto')),
    filledButtonTheme: FilledButtonThemeData(
      style: t.filledButtonTheme.style!.copyWith(
        textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w600, fontSize: 15)),
      ),
    ),
  );
}

/// La pantalla (392x733) dentro de un celular, con el título arriba y el aviso de que no es el Estado abajo.
class _Lamina extends StatelessWidget {
  final String titulo;
  final Widget pantalla;
  const _Lamina(this.titulo, this.pantalla);

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: DefaultTextStyle(
      style: const TextStyle(fontFamily: 'Roboto', color: Colors.white),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Marca.v700, Marca.v950]),
        ),
        child: Stack(children: [
          Positioned(top: -90, right: -70, child: _circulo(240)),
          Positioned(bottom: -60, left: -90, child: _circulo(260)),
          Column(children: [
            SizedBox(
              height: 112,
              child: Center(
                child: Text(titulo, textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w700)),
              ),
            ),
            Container(
              width: 270,
              height: 496,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF15102A),
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: FittedBox(
                  child: SizedBox(
                    width: 392,
                    height: 733,
                    child: Stack(children: [
                      MediaQuery(
                        data: const MediaQueryData(size: Size(392, 733), padding: EdgeInsets.only(top: 30), devicePixelRatio: 3),
                        child: MaterialApp(
                          useInheritedMediaQuery: true,
                          debugShowCheckedModeBanner: false,
                          theme: _tema(),
                          home: pantalla,
                        ),
                      ),
                      const Positioned(
                        top: 0,
                        left: 24,
                        right: 20,
                        height: 30,
                        child: Row(children: [
                          Text('8:00', style: TextStyle(color: Marca.cuerpo, fontSize: 13, fontWeight: FontWeight.w500)),
                          Spacer(),
                          Icon(Icons.wifi, size: 15, color: Marca.cuerpo),
                          SizedBox(width: 4),
                          Icon(Icons.signal_cellular_alt, size: 15, color: Marca.cuerpo),
                          SizedBox(width: 4),
                          Icon(Icons.battery_full, size: 15, color: Marca.cuerpo),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: Text('App privada e independiente. No es una entidad del Estado.',
                    style: TextStyle(fontSize: 10, color: Marca.v200)),
              ),
            ),
          ]),
        ]),
      ),
    ),
  );

  Widget _circulo(double d) => Container(
    width: d,
    height: d,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x14FFFFFF)),
  );
}

void main() {
  final avisos = jsonDecode(File('tool/capturas_avisos.json').readAsStringSync()) as Map<String, dynamic>;
  late HttpServer panel;
  var compras = 'inicio';

  setUpAll(() async {
    await initializeDateFormatting('es');
    Future<ByteData> leer(String f) async => ByteData.sublistView(await File('$_fuentes/$f').readAsBytes());
    final roboto = FontLoader('Roboto');
    for (final f in ['regular', 'medium', 'bold']) {
      roboto.addFont(leer('roboto-$f.ttf'));
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(leer('materialicons-regular.otf'))).load();
    // los avisos del celular no existen en esta PC: se responde que sí a todo
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (_) async => true,
    );
    // un panel de mentira en esta PC: la app pide su cuenta y sus avisos como siempre
    HttpOverrides.global = null;
    panel = await HttpServer.bind('127.0.0.1', 18233);
    panel.listen((r) async {
      final datos = r.uri.path.endsWith('/feed')
          ? {
              'generated_at': DateTime.now().copyWith(hour: 7, minute: 0).toIso8601String(),
              'purchases': avisos[compras],
              'jobs': avisos['empleos'],
            }
          : {'data': _cuenta};
      r.response.persistentConnection = false; // cada prueba abre la suya: una guardada no responde
      r.response.headers.contentType = ContentType.json;
      r.response.write(jsonEncode(datos));
      await r.response.close();
    });
  });
  tearDownAll(() => panel.close(force: true));

  Future<void> foto(WidgetTester tester, String archivo, String titulo, Widget pantalla, {Future<void> Function()? antes}) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      'favoritos': jsonEncode({for (final a in avisos['guardados'] as List) a['id']: a}),
    });
    HttpOverrides.global = null;
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_Lamina(titulo, pantalla));
    await tester.runAsync(() async {
      for (final logo in ['assets/logo.png', 'assets/logo_cabeza.png']) {
        await precacheImage(AssetImage(logo), tester.element(find.byType(Scaffold).first));
      }
    });
    // espera a que lleguen los avisos (al menos dos vueltas, para que el círculo de carga alcance a salir)
    for (var i = 0; i < 80 && (i < 2 || find.byType(CircularProgressIndicator).evaluate().isNotEmpty); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);
    if (antes != null) await antes();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(_Lamina), matchesGoldenFile('../../play-store/capturas-nuevas/$archivo.png'));
    await tester.pumpWidget(const SizedBox());
  }

  final cuenta = Account.fromJson(_cuenta);
  Widget inicio() => HomeScreen(key: UniqueKey(), account: cuenta, onLogout: () async {});

  testWidgets('1 inicio', (t) async {
    compras = 'inicio';
    await foto(t, '01-oportunidades', 'Cotizaciones del Estado,\ncada mañana', inicio());
  });
  testWidgets('2 preferencias', (t) => foto(t, '02-palabras', 'Elige tus palabras\ny tus regiones', PreferencesScreen(account: cuenta)));
  testWidgets('3 cierran', (t) async {
    compras = 'cierran';
    await foto(t, '03-cierran-pronto', 'Mira qué está\npor cerrar', inicio());
  });
  testWidgets('4 empleos', (t) async {
    compras = 'inicio';
    await foto(t, '04-empleos', 'Encuentra empleos\ncon su sueldo', inicio(), antes: () => t.tap(find.text('Empleos')));
  });
  testWidgets('5 guardados', (t) async {
    await foto(t, '05-guardados', 'Guarda y comparte\nlo que te interesa', inicio(), antes: () => t.tap(find.text('Guardados')));
  });
  testWidgets('6 ingreso', (t) => foto(t, '06-ingreso', 'Entra con tu Gmail,\nsin contraseñas', LoginScreen(onLoggedIn: (_) {}, googleEnabled: true)));
}
