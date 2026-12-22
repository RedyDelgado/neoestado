import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lo que se le muestra a la persona sobre la actualización.
enum UpdatePhase { none, available, downloading, ready }

/// Lo que se usa de Google Play. Aparte para poder probar [Updater] sin Play.
class PlayUpdates {
  const PlayUpdates();
  bool get supported => Platform.isAndroid;
  Future<AppUpdateInfo> check() => InAppUpdate.checkForUpdate();
  Future<AppUpdateResult> download() => InAppUpdate.startFlexibleUpdate();
  Future<void> install() => InAppUpdate.completeFlexibleUpdate();
  Stream<InstallStatus> get states => InAppUpdate.installUpdateListener;
}

/// Avisa de una versión nueva y la descarga con las actualizaciones dentro de la app de Google Play.
///
/// Siempre usa el modo «flexible» (se descarga mientras se sigue usando la app). El modo «inmediato» de Google ocupa
/// toda la pantalla, y aquí nunca se bloquea: una actualización crítica solo se avisa con más insistencia.
///
/// Si algo falla (sin internet, sin Play Store, instalada desde el APK de la web) no se muestra nada y la app sigue.
class Updater extends ChangeNotifier {
  Updater({this.play = const PlayUpdates(), DateTime Function()? clock}) : _now = clock ?? DateTime.now;
  static final Updater instance = Updater();

  /// inAppUpdatePriority (0 a 5) se fija al publicar con la Google Play Developer API; desde 4 es crítica.
  static const criticalPriority = 4;

  /// Tras «Más tarde» no se insiste con la misma versión normal durante este tiempo.
  static const snooze = Duration(days: 3);

  /// Al volver a la app no se consulta a Play más seguido que esto.
  static const recheck = Duration(hours: 4);

  static const _codeKey = 'update_later_code';
  static const _atKey = 'update_later_at';

  final PlayUpdates play;
  final DateTime Function() _now;

  UpdatePhase phase = UpdatePhase.none;
  bool critical = false;

  int? _code;
  DateTime? _lastCheck;
  bool _checking = false;
  bool _starting = false;
  StreamSubscription<InstallStatus>? _sub;

  void _set(UpdatePhase p) {
    if (phase == p) return;
    phase = p;
    notifyListeners();
  }

  /// Al abrir la app y al volver a ella. Nunca lanza errores.
  Future<void> check() async {
    if (!play.supported || _checking || _starting || phase == UpdatePhase.downloading || phase == UpdatePhase.ready) return;
    final last = _lastCheck;
    if (last != null && _now().difference(last) < recheck) return;
    _checking = true;
    try {
      final info = await play.check().timeout(const Duration(seconds: 20));
      _lastCheck = _now();
      if (info.installStatus == InstallStatus.downloaded) {
        _set(UpdatePhase.ready); // se descargó antes y quedó sin instalar
        return;
      }
      if (const [InstallStatus.pending, InstallStatus.downloading, InstallStatus.installing].contains(info.installStatus)) {
        _lastCheck = null; // sigue en curso de una vez anterior: se mira de nuevo al volver a la app
        _set(UpdatePhase.none);
        return;
      }
      if (info.updateAvailability != UpdateAvailability.updateAvailable || !info.flexibleUpdateAllowed) {
        _set(UpdatePhase.none);
        return;
      }
      _code = info.availableVersionCode;
      critical = info.updatePriority >= criticalPriority;
      if (!critical && await _snoozed()) {
        _set(UpdatePhase.none);
        return;
      }
      phase = UpdatePhase.available;
      notifyListeners(); // aunque ya estuviera: la crítica vuelve a avisar
    } catch (e) {
      debugPrint('Actualización: no se pudo comprobar ($e)');
    } finally {
      _checking = false;
    }
  }

  Future<bool> _snoozed() async {
    final prefs = await SharedPreferences.getInstance();
    final at = prefs.getInt(_atKey);
    if (at == null || prefs.getInt(_codeKey) != _code) return false;
    return _now().difference(DateTime.fromMillisecondsSinceEpoch(at)) < snooze;
  }

  /// «Más tarde». La normal se guarda unos días; la crítica deja su franja y vuelve a avisar al abrir la app.
  Future<void> later() async {
    if (phase == UpdatePhase.available && critical) return;
    final save = phase == UpdatePhase.available;
    _set(UpdatePhase.none);
    if (!save) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_codeKey, _code ?? 0);
      await prefs.setInt(_atKey, _now().millisecondsSinceEpoch);
    } catch (_) {}
  }

  /// «Actualizar»: Google Play pide su confirmación y descarga en segundo plano.
  Future<void> update() async {
    if (_starting) return;
    _starting = true;
    try {
      _sub ??= play.states.listen(_onState, onError: (_) {});
      final result = await play.download();
      if (result == AppUpdateResult.success) {
        _set(UpdatePhase.ready);
      } else if (result == AppUpdateResult.userDeniedUpdate && phase == UpdatePhase.available) {
        await later();
      } else {
        _failed();
      }
    } catch (e) {
      debugPrint('Actualización: no se pudo descargar ($e)');
      _failed();
    } finally {
      _starting = false;
    }
  }

  void _onState(InstallStatus s) {
    switch (s) {
      case InstallStatus.pending || InstallStatus.downloading:
        if (phase == UpdatePhase.available) _set(UpdatePhase.downloading);
      case InstallStatus.downloaded:
        _set(UpdatePhase.ready);
      case InstallStatus.failed || InstallStatus.canceled:
        _failed();
      default:
    }
  }

  /// Se cortó: se quita el aviso y se vuelve a intentar la próxima vez que se abra o se vuelva a la app.
  void _failed() {
    _lastCheck = null;
    _set(UpdatePhase.none);
  }

  /// «Reiniciar»: instala lo descargado; Google Play cierra la app y la vuelve a abrir.
  void install() {
    _failed(); // si no llegara a instalarse, se vuelve a ofrecer al volver a la app
    // Play no responde si sale bien (la app se reinicia), así que no se espera.
    unawaited(play.install().catchError((Object e) => debugPrint('Actualización: no se pudo instalar ($e)')));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
