import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../app_version.dart';
import '../config.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'about_screen.dart';

/// Entra con su correo (le llega un código) o con Google; quien es nuevo crea su cuenta igual y la prueba gratis.
class LoginScreen extends StatefulWidget {
  final void Function(Account) onLoggedIn;
  const LoginScreen({super.key, required this.onLoggedIn});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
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
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        setState(() => _error = 'No se pudo entrar con Google. Usa el código por correo.');
      }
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
    final msg = _registering
        ? await Api.instance.requestRegistrationCode(email, name)
        : await Api.instance.requestCode(email);
    setState(() {
      _codeSent = true;
      _info = msg;
    });
  });

  Future<void> _verify() => _run(() async {
    final code = _code.text.trim();
    if (code.length != 6) throw ApiException('El código tiene 6 dígitos.', 0);
    widget.onLoggedIn(await Api.instance.verifyCode(_email.text.trim(), code));
  });

  Future<void> _google() => _run(() async {
    final signIn = GoogleSignIn.instance;
    await signIn.initialize(
      serverClientId: Config.googleServerClientId,
      clientId: Platform.isIOS && Config.googleIosClientId.isNotEmpty ? Config.googleIosClientId : null,
    );
    final account = await signIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) throw ApiException('Google no entregó tus datos. Usa el código por correo.', 0);
    try {
      widget.onLoggedIn(await Api.instance.loginWithGoogle(idToken, register: _registering, name: account.displayName));
    } finally {
      await signIn.signOut(); // la sesión de la app es el token de NEOESTADO
    }
  });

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
                      Text(
                        _registering ? 'Crea tu cuenta y pruébala ${Config.trialDays} días gratis' : 'Entra con el correo con el que te registraste',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Marca.v950, fontWeight: FontWeight.w600),
                      ),
                      if (_registering) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Sin costo y sin pedirte ningún medio de pago.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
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
                      if (Config.googleEnabled && !_codeSent) ...[
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('o', style: TextStyle(color: scheme.onSurfaceVariant)),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 20),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _google,
                          icon: const Icon(Icons.account_circle_outlined),
                          label: const Text('Continuar con Google'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                        ),
                      ],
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
                            _registering ? 'Ya tengo cuenta' : 'Crear cuenta · ${Config.trialDays} días gratis',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () => AboutScreen.open(context),
                        icon: const Icon(Icons.info_outline, size: 18),
                        label: const Text('¿Qué es NEOESTADO?'),
                      ),
                      const SizedBox(height: 8),
                      // Exigido por Google Play para apps con información pública: no somos el Estado y de dónde sale.
                      Text(
                        avisoNoEsEstado,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Text('Fuentes oficiales', style: Theme.of(context).textTheme.labelLarge),
                      const FuentesOficiales(centrado: true),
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
