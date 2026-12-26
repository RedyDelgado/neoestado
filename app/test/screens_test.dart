import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoestado/api.dart';
import 'package:neoestado/favorites.dart';
import 'package:neoestado/models.dart';
import 'package:neoestado/screens/about_screen.dart';
import 'package:neoestado/screens/guide_screen.dart';
import 'package:neoestado/screens/login_screen.dart';
import 'package:neoestado/screens/preferences_screen.dart';
import 'package:neoestado/screens/splash_screen.dart';
import 'package:neoestado/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> card(WidgetTester tester, Map<String, dynamic> item, {required bool job, double text = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(text)),
        child: Scaffold(body: SingleChildScrollView(child: ItemCard(item: FeedItem.fromJson(item), job: job))),
      ),
    ));
  }

  testWidgets('el encabezado entra junto a los tres botones en un celular angosto y con letra grande', (tester) async {
    for (final (width, text) in [(320.0, 1.0), (360.0, 1.0), (360.0, 1.5)]) {
      tester.view.physicalSize = Size(width, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(width, 640), textScaler: TextScaler.linear(text)),
          child: Scaffold(
            appBar: AppBar(centerTitle: false, title: const Brand(subtitle: 'Compras públicas y empleo'), actions: [
              for (final i in [Icons.refresh, Icons.tune, Icons.more_vert]) IconButton(onPressed: () {}, icon: Icon(i)),
            ]),
          ),
        ),
      ));
      expect(tester.takeException(), isNull, reason: '$width x$text');
      expect(tester.getRect(find.text('Compras públicas y empleo')).right,
          lessThanOrEqualTo(tester.getRect(find.byIcon(Icons.refresh)).left), reason: '$width x$text');
    }
  });

  testWidgets('el monto usa coma para los miles, como los sueldos', (tester) async {
    await card(tester, {'id': 'm-1', 'titulo': 'Cemento', 'monto': 1234567}, job: false);
    expect(find.text('S/ 1,234,567'), findsOneWidget);
  });

  testWidgets('un sueldo largo con fecha entra en un celular angosto y con letra grande', (tester) async {
    await card(tester, {
      'id': 'e-1',
      'titulo': 'Ingeniero civil',
      'sueldo': 'S/ 11,400 – S/ 21,599',
      'cierre': DateTime.now().add(const Duration(hours: 30)).toIso8601String(),
      'nuevo': true,
    }, job: true, text: 1.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('las fuentes oficiales están todas en «¿Qué es NEOESTADO?» (Google Play)', (tester) async {
    tester.view.physicalSize = const Size(400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    for (final portal in ['gob.pe/703-', 'gob.pe/7505-', 'gob.pe/23475-', 'gob.pe/talentoperu']) {
      expect(find.textContaining(portal, findRichText: true), findsOneWidget, reason: portal);
    }
    // los portales que bloquean conexiones del extranjero no van como fuente: el revisor de Google no puede abrirlos
    expect(find.textContaining(RegExp(r'seace\.gob\.pe|empleosperu\.gob\.pe|servir\.gob\.pe'), findRichText: true), findsNothing);
    expect(find.text(avisoSoloPeru), findsOneWidget);
  });

  testWidgets('la UNIQ solo se nombra a quien el administrador autoriza', (tester) async {
    tester.view.physicalSize = const Size(400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uniq = find.textContaining(RegExp('uniq', caseSensitive: false), findRichText: true);
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    expect(uniq, findsNothing);
    await tester.pumpWidget(MaterialApp(home: LoginScreen(key: UniqueKey(), onLoggedIn: (_) {}, googleEnabled: true)));
    expect(uniq, findsNothing);
    await tester.pumpWidget(const MaterialApp(home: AboutScreen(uniq: true)));
    expect(find.textContaining('cotizaciones.uniq.edu.pe', findRichText: true), findsOneWidget);
  });

  test('al eliminar la cuenta no queda nada guardado en el celular', () async {
    SharedPreferences.setMockInitialValues({});
    await Favorites.toggle(FeedItem.fromJson({'id': 'm-1', 'titulo': 'Cemento'}));
    await Favorites.load();
    expect(Favorites.has('m-1'), isTrue);
    await Favorites.clear();
    await Favorites.load();
    expect(Favorites.items.value, isEmpty);
  });

  testWidgets('el logo de inicio se anima, sigue brillando y se puede cerrar en cualquier momento', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox()); // no deja temporizadores pendientes
  });

  testWidgets('con las animaciones apagadas el logo de inicio sale quieto', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(data: MediaQueryData(disableAnimations: true), child: SplashScreen()),
    ));
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('ingreso con Google', () {
    late List<(bool, String?)> calls;
    late int entered;

    Future<void> open(WidgetTester tester, {required bool exists, String? idToken = 'tok', bool trial = true}) async {
      calls = [];
      entered = 0;
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: LoginScreen(
          onLoggedIn: (_) => entered++,
          googleEnabled: true,
          pickGoogle: () async => (idToken: idToken, email: 'luz@gmail.com', name: 'Luz Quispe'),
          loginWithGoogle: (token, {register = false, name}) async {
            calls.add((register, name));
            if (!exists && !register) throw ApiException('No está registrado.', 404, {'can_register': true});
            return Account.fromJson({
              'trial': trial,
              'days_left': 15,
              'preferences': {
                'purchases': {'enabled': false},
                'jobs': {'enabled': false},
              },
            });
          },
        ),
      ));
      expect(find.byType(TextField), findsNothing); // nada que escribir
      expect(find.byType(FuentesOficiales), findsNothing); // van en «¿Qué es NEOESTADO?», con su enlace a la vista
      expect(find.textContaining('Fuentes oficiales'), findsOneWidget);
      await tester.tap(find.text('Continuar con Google'));
      // sin pumpAndSettle: el círculo de carga sigue girando detrás del cuadro
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('quien ya tiene cuenta entra de frente', (tester) async {
      await open(tester, exists: true);
      expect(entered, 1);
      expect(calls, [(false, null)]);
    });

    testWidgets('quien es nuevo confirma y su nombre sale de Google', (tester) async {
      await open(tester, exists: false);
      expect(entered, 0);
      expect(find.text('Luz Quispe'), findsOneWidget);
      expect(find.text('luz@gmail.com'), findsOneWidget);
      await tester.tap(find.text('Crear mi cuenta'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('15 días gratis para probar'), findsOneWidget); // el regalo se cuenta al crearla
      expect(entered, 0);
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
      expect(entered, 1);
      expect(calls, [(false, null), (true, 'Luz Quispe')]);
    });

    testWidgets('sin prueba gratis no sale el mensaje del regalo', (tester) async {
      await open(tester, exists: false, trial: false);
      await tester.tap(find.text('Crear mi cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('Empezar'), findsNothing);
      expect(entered, 1);
    });

    testWidgets('el botón dice solo «Crear cuenta»', (tester) async {
      await open(tester, exists: true, idToken: null);
      expect(find.text('Crear cuenta'), findsOneWidget);
    });

    testWidgets('si cancela no se crea nada', (tester) async {
      await open(tester, exists: false);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(entered, 0);
      expect(calls, [(false, null)]);
    });

    testWidgets('si Google falla queda el código por correo', (tester) async {
      await open(tester, exists: true, idToken: null);
      expect(calls, isEmpty);
      expect(find.text('Recibir código'), findsOneWidget);
      await tester.tap(find.text('Volver a Google'));
      await tester.pumpAndSettle();
      expect(find.text('Continuar con Google'), findsOneWidget);
    });
  });

  testWidgets('la UNIQ no se puede activar desde la app; solo se informa a quien ya la tiene', (tester) async {
    Future<void> open(bool uniq) => tester.pumpWidget(MaterialApp(
          home: PreferencesScreen(
            key: ValueKey(uniq),
            account: Account.fromJson({
              'preferences': {
                'purchases': {'enabled': true, 'uniq': uniq},
                'jobs': {'enabled': false},
              },
            }),
          ),
        ));
    await open(false);
    expect(find.textContaining('UNIQ'), findsNothing);
    await open(true);
    expect(find.text('Cotizaciones de la UNIQ'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNWidgets(2)); // solo cotizaciones y empleos
  });

  testWidgets('guardar agrega lo escrito sin tocar «+» y avisa si no se puede', (tester) async {
    final account = Account.fromJson({
      'limits': {'keywords': 1},
      'preferences': {
        'purchases': {'enabled': true},
        'jobs': {'enabled': false},
      },
    });
    await tester.pumpWidget(MaterialApp(home: PreferencesScreen(account: account)));
    await tester.enterText(find.byType(TextField).first, 'cemento, fierro');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('Revisa lo marcado en rojo.'), findsOneWidget); // pasa del límite: no se guarda ni se pierde

    final key = GlobalKey<TagEditorState>();
    var values = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TagEditor(key: key, label: 'Palabras', hint: '', values: values, onChanged: (v) => values = v)),
    ));
    await tester.enterText(find.byType(TextField), 'cemento');
    expect(key.currentState!.commit(), isTrue);
    expect(values, ['cemento']);
  });

  testWidgets('la guía se recorre hasta el final en un celular angosto y con letra grande', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => MediaQuery(data: const MediaQueryData(textScaler: TextScaler.linear(1.6)), child: child!),
      home: Builder(
        builder: (context) => TextButton(onPressed: () => GuideScreen.open(context, finish: 'Elegir'), child: const Text('abrir')),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    for (var paso = 1; paso <= 4; paso++) {
      expect(find.text('Paso $paso de 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(find.text('Saltar'), paso < 4 ? findsOneWidget : findsNothing);
      await tester.tap(find.text(paso < 4 ? 'Siguiente' : 'Elegir'));
      await tester.pumpAndSettle();
    }
    expect(find.byType(GuideScreen), findsNothing);
  });

  test('la guía sale sola una vez por cuenta', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await GuideScreen.firstTime('ana@example.com'), isTrue);
    expect(await GuideScreen.firstTime('ana@example.com'), isFalse);
    expect(await GuideScreen.firstTime('luis@example.com'), isTrue);
  });
}
