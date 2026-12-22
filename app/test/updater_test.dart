import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoestado/app_version.dart';
import 'package:neoestado/update_notice.dart';
import 'package:neoestado/updater.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePlay extends PlayUpdates {
  UpdateAvailability availability = UpdateAvailability.updateAvailable;
  InstallStatus status = InstallStatus.unknown;
  int priority = 0;
  int code = 8;
  Object? error;
  int checks = 0;
  int installs = 0;
  Completer<AppUpdateResult> result = Completer();
  final events = StreamController<InstallStatus>.broadcast(sync: true);

  @override
  bool get supported => true;
  @override
  Future<AppUpdateInfo> check() async {
    checks++;
    if (error != null) throw error!;
    return AppUpdateInfo(
      updateAvailability: availability,
      immediateUpdateAllowed: true,
      immediateAllowedPreconditions: null,
      flexibleUpdateAllowed: true,
      flexibleAllowedPreconditions: null,
      availableVersionCode: code,
      installStatus: status,
      packageName: 'pe.neoestado.app',
      clientVersionStalenessDays: null,
      updatePriority: priority,
    );
  }

  @override
  Future<AppUpdateResult> download() => result.future;
  @override
  Future<void> install() async => installs++;
  @override
  Stream<InstallStatus> get states => events.stream;
}

void main() {
  late FakePlay play;
  late DateTime now;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    play = FakePlay();
    now = DateTime(2027);
  });
  Updater make() => Updater(play: play, clock: () => now);

  Future<Updater> open(WidgetTester t) async {
    final u = make();
    final key = GlobalKey<NavigatorState>();
    await t.pumpWidget(MaterialApp(
      navigatorKey: key,
      builder: (_, child) => UpdateNotice(navigatorKey: key, updater: u, child: child!),
      home: const Scaffold(body: Text('contenido')),
    ));
    await t.pumpAndSettle();
    return u;
  }

  test('sin internet o sin Play no avisa ni falla, y reintenta', () async {
    play.error = Exception('sin red');
    final u = make();
    await u.check();
    expect(u.phase, UpdatePhase.none);
    play.error = null;
    await u.check();
    expect(u.phase, UpdatePhase.available);
  });

  test('sin versión nueva no avisa y no vuelve a preguntar enseguida', () async {
    play.availability = UpdateAvailability.updateNotAvailable;
    final u = make();
    await u.check();
    await u.check();
    expect(u.phase, UpdatePhase.none);
    expect(play.checks, 1);
  });

  test('«Más tarde» calla 3 días, salvo que salga otra versión', () async {
    final u = make();
    await u.check();
    await u.later();
    final otra = make();
    await otra.check();
    expect(otra.phase, UpdatePhase.none);
    play.code = 9;
    final nueva = make();
    await nueva.check();
    expect(nueva.phase, UpdatePhase.available);
    play.code = 8;
    now = now.add(const Duration(days: 4));
    final despues = make();
    await despues.check();
    expect(despues.phase, UpdatePhase.available);
  });

  test('una descarga que falla quita el aviso', () async {
    final u = make();
    await u.check();
    final f = u.update();
    play.events.add(InstallStatus.downloading);
    expect(u.phase, UpdatePhase.downloading);
    play.result.completeError(Exception('cortado'));
    await f;
    expect(u.phase, UpdatePhase.none);
  });

  test('lo descargado antes se ofrece al abrir', () async {
    play.status = InstallStatus.downloaded;
    final u = make();
    await u.check();
    expect(u.phase, UpdatePhase.ready);
  });

  testWidgets('normal: actualizar, descargar y reiniciar con la app a la vista', (t) async {
    play.result = Completer(); // dentro del reloj simulado de la prueba
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await open(t);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Más tarde'), findsOneWidget);
    await t.tap(find.text('Actualizar'));
    play.events.add(InstallStatus.downloading);
    await t.pumpAndSettle();
    expect(find.textContaining('Descargando'), findsOneWidget);
    expect(find.text('contenido'), findsOneWidget);
    play.result.complete(AppUpdateResult.success);
    await t.pumpAndSettle();
    await t.tap(find.text('Reiniciar'));
    await t.pumpAndSettle();
    expect(play.installs, 1);
  });

  testWidgets('crítica: insiste con un cuadro que se puede cerrar y deja la franja', (t) async {
    play.priority = 5;
    await open(t);
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Más tarde'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Actualización importante pendiente.'), findsOneWidget);
    expect(find.text('contenido'), findsOneWidget);
  });

  testWidgets('la versión sale de la app instalada', (t) async {
    PackageInfo.setMockInitialValues(
        appName: 'NEOESTADO', packageName: 'pe.neoestado.app', version: '9.8.7', buildNumber: '1', buildSignature: '');
    await t.pumpWidget(const MaterialApp(home: AppVersion()));
    await t.pumpAndSettle();
    expect(find.text('Versión 9.8.7'), findsOneWidget);
  });
}
