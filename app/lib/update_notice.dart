import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'updater.dart';

/// Envuelve toda la app (MaterialApp.builder): comprueba al abrir y al volver, y pone el aviso en una franja al pie.
/// La app queda siempre usable; la actualización crítica muestra además un cuadro que se puede cerrar.
class UpdateNotice extends StatefulWidget {
  const UpdateNotice({super.key, required this.navigatorKey, required this.child, this.updater});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;
  final Updater? updater;

  @override
  State<UpdateNotice> createState() => _UpdateNoticeState();
}

class _UpdateNoticeState extends State<UpdateNotice> with WidgetsBindingObserver {
  late final Updater _updater = widget.updater ?? Updater.instance;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updater.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updater.check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _updater.removeListener(_changed);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _updater.check();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (_updater.phase == UpdatePhase.available && _updater.critical) unawaited(_criticalDialog());
  }

  Future<void> _criticalDialog() async {
    final context = widget.navigatorKey.currentContext;
    if (_dialogOpen || context == null) return;
    _dialogOpen = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.system_update, color: Marca.v700),
        title: const Text('Actualización importante'),
        content: const Text(
          'Esta versión corrige algo importante. Te recomendamos actualizar ahora: se descarga mientras sigues usando la app.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Más tarde')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Actualizar')),
        ],
      ),
    );
    _dialogOpen = false;
    if (ok == true) await _updater.update();
  }

  @override
  Widget build(BuildContext context) {
    // con el teclado abierto se oculta para no quitar espacio
    final show = _updater.phase != UpdatePhase.none && MediaQuery.viewInsetsOf(context).bottom == 0;
    return Column(children: [
      Expanded(child: MediaQuery.removePadding(context: context, removeBottom: show, child: widget.child)),
      if (show) _Strip(updater: _updater),
    ]);
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.updater});
  final Updater updater;

  @override
  Widget build(BuildContext context) {
    final critical = updater.critical;
    final (text, action, onAction, dismiss) = switch (updater.phase) {
      UpdatePhase.downloading => ('Descargando la actualización. Puedes seguir usando la app.', null, null, 'Ocultar'),
      UpdatePhase.ready => ('La actualización está lista. La app se reiniciará.', 'Reiniciar', updater.install, 'Más tarde'),
      _ when critical => ('Actualización importante pendiente.', 'Actualizar', updater.update, null),
      _ => ('Hay una versión nueva de NEOESTADO.', 'Actualizar', updater.update, 'Más tarde'),
    };
    return Material(
      color: critical ? Marca.v100 : Marca.v50,
      shape: const Border(top: BorderSide(color: Marca.v200)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(text, style: const TextStyle(color: Marca.v950, fontWeight: FontWeight.w500)),
              ),
              // Wrap: con la letra del celular muy grande los botones bajan de línea en vez de cortarse
              Wrap(spacing: 4, alignment: WrapAlignment.end, children: [
                if (dismiss != null) TextButton(onPressed: updater.later, child: Text(dismiss)),
                if (action != null) FilledButton(onPressed: onAction, child: Text(action)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
