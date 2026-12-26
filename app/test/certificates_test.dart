import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la app lleva las raíces públicas que Android 7.0 no trae y el archivo se puede cargar', () {
    final file = File('assets/ca.pem');
    // CA de Caddy, ISRG Root X1 y X2 (Let's Encrypt), GTS Root R1 y R4 (Google)
    expect('BEGIN CERTIFICATE'.allMatches(file.readAsStringSync()).length, greaterThanOrEqualTo(5));
    SecurityContext(withTrustedRoots: true).setTrustedCertificatesBytes(file.readAsBytesSync());
  });

  test('neoestado.com se verifica solo con las raíces que lleva la app', () async {
    final context = SecurityContext(withTrustedRoots: false)..setTrustedCertificatesBytes(File('assets/ca.pem').readAsBytesSync());
    final socket = await SecureSocket.connect('neoestado.com', 443, context: context, timeout: const Duration(seconds: 15));
    socket.destroy();
  }, skip: Platform.environment['PROBAR_RED'] == null ? 'necesita internet: PROBAR_RED=1 flutter test' : null);
}
