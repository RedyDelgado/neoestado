import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Pantalla de inicio: la cabeza del logo sigue donde la dejó Android, sube apenas y debajo se revela suavemente el
/// nombre NEOESTADO, que luego brilla. Todo es un solo movimiento lento, sin cortes.
/// Mientras la app sigue cargando el brillo se repite; con las animaciones apagadas en el celular sale quieto.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Lo que dura la aparición y el primer brillo: la app espera al menos esto al abrirse.
  static const intro = Duration(milliseconds: 3000);

  /// Deja lista la imagen antes del primer cuadro, para que la cabeza no parpadee al pasar del arranque de Android.
  static Future<void> preload() {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    _SplashScreenState._logo
        .resolve(ImageConfiguration.empty)
        .addListener(ImageStreamListener((_, _) => finish(), onError: (_, _) => finish()));
    return done.future.timeout(const Duration(seconds: 1), onTimeout: () {});
  }

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  static const _logo = AssetImage('assets/logo.png');
  static const _size = 219.0; // con esta medida la cabeza calza con la del arranque de Android
  static const _rise = Interval(0, 0.6, curve: Curves.easeInOutCubic);

  late final _reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  late final _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  Timer? _again;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
      return;
    }
    // primero la imagen lista: si no, la animación corre sin nada que mostrar
    precacheImage(_logo, context).whenComplete(_play);
  }

  Future<void> _play() async {
    if (!mounted) return;
    _reveal.forward();
    _again = Timer(const Duration(milliseconds: 1500), _glow); // el brillo entra cuando el nombre termina de asentarse
  }

  void _glow() {
    if (!mounted) return;
    _shine.forward(from: 0);
    _again = Timer(const Duration(milliseconds: 2600), _glow);
  }

  @override
  void dispose() {
    _again?.cancel();
    _reveal.dispose();
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white, // el fondo del logo
        body: Center(
          child: Semantics(
            label: 'NEOESTADO, cargando',
            image: true,
            child: AnimatedBuilder(
              animation: Listenable.merge([_reveal, _shine]),
              builder: (_, _) => Column(mainAxisSize: MainAxisSize.min, children: [
                // empieza centrada, igual que el ícono de arranque de Android, y sube a su sitio
                Transform.translate(offset: Offset(0, _size / 9 * (1 - _rise.transform(_reveal.value))), child: _part(top: true)),
                _name(),
              ]),
            ),
          ),
        ),
      );

  Widget _name() {
    // un borde muy difuminado avanza de izquierda a derecha mientras todo el nombre gana color
    const soft = 0.9;
    final edge = const Interval(0.2, 1, curve: Curves.easeInOutSine).transform(_reveal.value) * (1 + soft);
    final alpha = const Interval(0.2, 0.9, curve: Curves.easeInOut).transform(_reveal.value);
    final revealed = Opacity(
      opacity: alpha,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => LinearGradient(
          begin: Alignment(-1 + 2 * (edge - soft), 0),
          end: Alignment(-1 + 2 * edge, 0),
          colors: const [Colors.white, Color(0x00FFFFFF)],
        ).createShader(r),
        child: _part(top: false),
      ),
    );
    if (!_shine.isAnimating) return revealed;
    final x = Curves.easeInOutSine.transform(_shine.value) * 1.8 - 0.4; // el centro del brillo, de lado a lado
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment(-1 + 2 * (x - 0.35), -0.3),
        end: Alignment(-1 + 2 * (x + 0.35), 0.3),
        colors: const [Color(0x00FFFFFF), Color(0x99FFFFFF), Color(0x00FFFFFF)], // blanco: sobre el fondo no se nota
      ).createShader(r),
      child: revealed,
    );
  }

  /// El logo es una sola imagen: arriba la cabeza y abajo el nombre.
  static const _split = 283 / 360;
  Widget _part({required bool top}) => ClipRect(
        child: Align(
          alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
          heightFactor: top ? _split : 1 - _split,
          child: const Image(image: _logo, width: _size, height: _size),
        ),
      );
}
