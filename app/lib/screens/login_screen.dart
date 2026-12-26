import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../app_version.dart';
import '../config.dart';
import '../google_logo.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'about_screen.dart';

/// Lo que entrega la cuenta de Google elegida en el celular.
typedef GoogleUser = ({String? idToken, String email, String? name});

/// Entra o crea su cuenta con el Gmail del celular (nombre y correo salen de ahí). «Usar otro correo» queda para
/// quien no tiene Google o se registró con otro correo: le llega un código. Quien es nuevo la prueba gratis.
class LoginScreen extends StatefulWidget {
  final void Function(Account) onLoggedIn;
  final bool googleEnabled;

  /// Solo para las pruebas: reemplazan a Google y al panel.
  final Future<GoogleUser> Function()? pickGoogle;
  final Future<Account> Function(String idToken, {bool register, String? name})? loginWithGoogle;

  const LoginScreen({
    super.key,
    required this.onLoggedIn,
    this.googleEnabled = Config.googleEnabled,
    this.pickGoogle,
    this.loginWithGoogle,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
  late bool _byEmail = !widget.googleEnabled; // sin Google, el correo es la única forma
  bool _registering = false;
  bool _codeSent = false;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      setState(() {
        if (e.canRegister) {
          _registering = true;
          _error = 'Ese correo aún no tiene cuenta. Créala aquí y prueba ${Config.trialDays} días gratis.';
        } else {
          _error = e.message;
        }
      });
    } catch (_) {
      setState(() => _error = 'Algo salió mal. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() => _run(() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw ApiException('Escribe un correo válido.', 0);
    }
    final name = _name.text.trim();
    if (_registering && name.isEmpty) throw ApiException('Escribe tu nombre.', 0);
    final msg = _registering ? await Api.instance.requestRegistrationCode(email, name) : await Api.instance.requestCode(email);
    setState(() {
      _codeSent = true;
      _info = msg;
    });
  });

  Future<void> _verify() => _run(() async {
    final code = _code.text.trim();
    if (code.length != 6) throw ApiException('El código tiene 6 dígitos.', 0);
    final account = await Api.instance.verifyCode(_email.text.trim(), code);
    if (_registering) await _welcome(account);
    widget.onLoggedIn(account);
  });

  /// La cuenta de Google del celular: de ahí salen el correo y el nombre, sin escribir nada.
  Future<GoogleUser> _pickGoogle() async {
    final signIn = GoogleSignIn.instance;
    await signIn.initialize(
      serverClientId: Config.googleServerClientId,
      clientId: Platform.isIOS && Config.googleIosClientId.isNotEmpty ? Config.googleIosClientId : null,
    );
    final account = await signIn.authenticate();
    final user = (idToken: account.authentication.idToken, email: account.email, name: account.displayName);
    await signIn.signOut(); // la sesión de la app es el token de NEOESTADO
    return user;
  }

  Future<void> _google() => _run(() async {
    final GoogleUser user;
    try {
      user = await (widget.pickGoogle ?? _pickGoogle)();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      throw _googleFailed();
    } on PlatformException {
      throw _googleFailed();
    }
    final idToken = user.idToken;
    if (idToken == null) throw _googleFailed();
    final login = widget.loginWithGoogle ?? Api.instance.loginWithGoogle;
    try {
      widget.onLoggedIn(await login(idToken));
    } on ApiException catch (e) {
      if (!e.canRegister) rethrow;
      // se confirma antes de crear: quien ya paga con otro correo no se hace una segunda cuenta sin querer
      if (!await _confirmNew(user)) return;
      final account = await login(idToken, register: true, name: user.name);
      await _welcome(account);
      widget.onLoggedIn(account);
    }
  });

  ApiException _googleFailed() {
    _byEmail = true; // que siempre le quede cómo entrar
    return ApiException('No se pudo usar tu cuenta de Google. Entra con un código a tu correo.', 0);
  }

  Future<bool> _confirmNew(GoogleUser user) async {
    if (!mounted) return false;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crea tu cuenta'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((user.name ?? '').isNotEmpty) Text(user.name!, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(user.email),
              const SizedBox(height: 12),
              const Text('${Config.trialDays} días gratis, sin pedirte ningún medio de pago.'),
              const SizedBox(height: 12),
              Text('¿Ya tienes cuenta con otro correo? Cancela y entra con ese.', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Crear mi cuenta')),
        ],
      ),
    );
    return yes == true;
  }

  /// Al crear la cuenta se le cuenta el regalo una vez. Quien ya pagaba y tocó «Crear cuenta» no lo ve.
  Future<void> _welcome(Account account) async {
    final days = account.daysLeft ?? 0;
    if (!mounted || !account.trial || days < 1) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.card_giftcard, size: 40, color: Marca.v800),
        title: const Text('¡Tu cuenta está lista!', textAlign: TextAlign.center),
        content: Text(
          'Tienes ${days == 1 ? '1 día' : '$days días'} gratis para probar NEOESTADO, sin pedirte ningún medio de pago.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Empezar'))],
      ),
    );
  }

  List<Widget> _googleFirst(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return [
      Text(
        'Entra o crea tu cuenta con tu Gmail',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Marca.v950, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 4),
      Text(
        '¿Eres nuevo? Pruébala ${Config.trialDays} días gratis, sin escribir tus datos.',
        textAlign: TextAlign.center,
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: _busy ? null : _google,
        icon: _busy
            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
            : const GoogleLogo(),
        label: const Text('Continuar con Google'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          side: const BorderSide(color: Color(0xFF747775)),
          elevation: 1,
        ),
      ),
      if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))],
      const SizedBox(height: 12),
      Text(
        'Al crear tu cuenta aceptas los términos del servicio y la política de privacidad.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
      ),
      TextButton(onPressed: () => openUrl(context, '${Config.apiUrl}/terminos'), child: const Text('Términos del servicio')),
      TextButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                _byEmail = true;
                _error = null;
              }),
        child: const Text('Usar otro correo'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: FullLogo(height: 150)),
                      const SizedBox(height: 8),
                      Text(
                        'Cotizaciones del Estado y ofertas de empleo, cada mañana en tu celular.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      if (!_byEmail)
                        ..._googleFirst(context)
                      else ...[
                        Text(
                          _registering
                              ? 'Crea tu cuenta y pruébala ${Config.trialDays} días gratis'
                              : 'Entra con el correo con el que te registraste',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Marca.v950, fontWeight: FontWeight.w600),
                        ),
                        if (_registering) ...[
                          const SizedBox(height: 4),
                          Text('Sin costo y sin pedirte ningún medio de pago.', style: TextStyle(color: scheme.onSurfaceVariant)),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _name,
                            enabled: !_codeSent && !_busy,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            maxLength: 50,
                            decoration: const InputDecoration(
                              labelText: 'Tu nombre',
                              prefixIcon: Icon(Icons.person_outline),
                              counterText: '',
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          controller: _email,
                          enabled: !_codeSent && !_busy,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(labelText: 'Correo (Gmail)', prefixIcon: Icon(Icons.mail_outline)),
                          onSubmitted: (_) => _sendCode(),
                        ),
                        if (_codeSent) ...[
                          const SizedBox(height: 12),
                          if (_info != null) Text(_info!, style: TextStyle(color: scheme.primary)),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _code,
                            enabled: !_busy,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: const TextStyle(fontSize: 24, letterSpacing: 8),
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(labelText: 'Código de 6 dígitos', counterText: ''),
                            onSubmitted: (_) => _verify(),
                          ),
                        ],
                        if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: TextStyle(color: scheme.error))],
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _busy ? null : (_codeSent ? _verify : _sendCode),
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                          child: _busy
                              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(_codeSent ? (_registering ? 'Crear mi cuenta' : 'Entrar') : 'Recibir código'),
                        ),
                        if (_codeSent)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _codeSent = false;
                                    _code.clear();
                                    _info = null;
                                  }),
                            child: const Text('Cambiar de correo o pedir otro código'),
                          ),
                        if (_registering) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Al crear tu cuenta aceptas los términos del servicio y la política de privacidad.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          TextButton(
                            onPressed: () => openUrl(context, '${Config.apiUrl}/terminos'),
                            child: const Text('Términos del servicio'),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (!_codeSent)
                          FilledButton.tonal(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _registering = !_registering;
                                    _error = null;
                                  }),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              backgroundColor: Marca.v100,
                              foregroundColor: Marca.v800,
                            ),
                            child: Text(
                              _registering ? 'Ya tengo cuenta' : 'Crear cuenta',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (widget.googleEnabled && !_codeSent)
                          TextButton.icon(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _byEmail = false;
                                    _error = null;
                                  }),
                            icon: const Icon(Icons.arrow_back, size: 18),
                            label: const Text('Volver a Google'),
                          ),
                      ],
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () => AboutScreen.open(context),
                        icon: const Icon(Icons.info_outline, size: 18),
                        label: const Text('¿Qué es NEOESTADO?\nFuentes oficiales', textAlign: TextAlign.center),
                      ),
                      const SizedBox(height: 8),
                      // Exigido por Google Play para apps con información pública: no somos el Estado. La lista de
                      // fuentes está en «¿Qué es NEOESTADO?», el enlace de arriba: no lo quites ni lo escondas.
                      Text(
                        avisoNoEsEstado,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: () => openUrl(context, '${Config.apiUrl}/privacidad'),
                        child: const Text('Política de privacidad'),
                      ),
                      TextButton.icon(
                        onPressed: () => openUrl(context, Config.facebook),
                        icon: const Icon(Icons.facebook, size: 18),
                        label: const Text('Síguenos en Facebook'),
                      ),
                      const AppVersion(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
