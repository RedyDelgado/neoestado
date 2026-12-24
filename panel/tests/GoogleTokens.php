<?php

namespace Tests;

use Firebase\JWT\JWT;
use Illuminate\Support\Facades\Http;

/** Hace de Google en las pruebas: firma ID tokens con una clave propia y publica la clave pública. */
trait GoogleTokens
{
    private static ?string $googleKey = null;

    private static array $googleJwk = [];

    protected function fakeGoogle(): void
    {
        self::makeGoogleKey();
        Http::fake(['www.googleapis.com/oauth2/v3/certs' => Http::response(['keys' => [self::$googleJwk]], 200, ['Cache-Control' => 'public, max-age=20000'])]);
    }

    protected function googleToken(string $email, array $claims = [], string $kid = 'prueba'): string
    {
        self::makeGoogleKey();

        return JWT::encode([
            'aud' => 'web-client', 'iss' => 'https://accounts.google.com', 'email' => $email, 'email_verified' => true,
            'iat' => time(), 'exp' => time() + 3600, ...$claims,
        ], self::$googleKey, 'RS256', $kid);
    }

    private static function makeGoogleKey(): void
    {
        if (self::$googleKey) {
            return;
        }
        // en Windows PHP no encuentra su openssl.cnf: se le da uno mínimo
        $conf = tempnam(sys_get_temp_dir(), 'ssl');
        file_put_contents($conf, "[req]\ndistinguished_name=dn\n[dn]\n");
        $options = ['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA, 'config' => $conf];
        $key = openssl_pkey_new($options);
        openssl_pkey_export($key, $pem, null, $options);
        unlink($conf);
        $rsa = openssl_pkey_get_details($key)['rsa'];
        $url = fn (string $bytes) => rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=');
        self::$googleKey = $pem;
        self::$googleJwk = ['kty' => 'RSA', 'alg' => 'RS256', 'use' => 'sig', 'kid' => 'prueba', 'n' => $url($rsa['n']), 'e' => $url($rsa['e'])];
    }
}
