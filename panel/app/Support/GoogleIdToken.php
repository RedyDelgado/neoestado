<?php

namespace App\Support;

use Firebase\JWT\JWK;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use Throwable;

/**
 * Comprueba un ID token de «Ingresar con Google» y devuelve el correo verificado.
 *
 * La firma se valida aquí con las claves públicas de Google, que se guardan en caché: no se consulta a Google en cada
 * ingreso. El servicio «tokeninfo» es solo para depurar (Google lo limita y falla a ratos), no lo uses.
 */
class GoogleIdToken
{
    private const KEYS_URL = 'https://www.googleapis.com/oauth2/v3/certs';

    private const CACHE = 'google-id-token-keys';

    /**
     * @return string|null el correo (en minúsculas) si el token es válido y de uno de nuestros clientes OAuth
     *
     * @throws RuntimeException si hacen falta las claves de Google y no responde
     */
    public static function email(string $idToken): ?string
    {
        $clientIds = config('panel.app.google_client_ids');
        $kid = self::keyId($idToken);
        if (! $clientIds || ! $kid) {
            return null;
        }
        $keys = self::keys($kid);
        if (! isset($keys[$kid])) {
            return null;
        }
        try {
            JWT::$leeway = 60; // relojes que no van exactos
            $claims = (array) JWT::decode($idToken, $keys); // firma y vencimiento
        } catch (Throwable) {
            return null;
        }
        $valid = in_array($claims['aud'] ?? null, $clientIds, true)
            && in_array($claims['iss'] ?? null, ['accounts.google.com', 'https://accounts.google.com'], true)
            && isset($claims['exp'])
            && filter_var($claims['email_verified'] ?? false, FILTER_VALIDATE_BOOLEAN);

        return $valid && ! empty($claims['email']) ? mb_strtolower($claims['email']) : null;
    }

    private static function keyId(string $idToken): ?string
    {
        $parts = explode('.', $idToken);
        $header = count($parts) === 3 ? json_decode((string) base64_decode(strtr($parts[0], '-_', '+/')), true) : null;

        return is_string($header['kid'] ?? null) ? $header['kid'] : null;
    }

    /**
     * Claves públicas de Google por su «kid». Se renuevan cuando vencen o cuando llega una que no se conoce (Google las
     * rota), como mucho una vez por minuto para que un token inventado no dispare consultas.
     *
     * @return array<string, Key>
     */
    private static function keys(string $kid): array
    {
        $set = Cache::get(self::CACHE);
        $known = is_array($set) && in_array($kid, array_column($set['keys'] ?? [], 'kid'), true);
        if (! $known && (! $set || Cache::add(self::CACHE.'-refresh', true, 60))) {
            $set = self::download() ?? $set;
        }
        if (! $set) {
            throw new RuntimeException('Google no respondió.');
        }

        return JWK::parseKeySet($set, 'RS256');
    }

    private static function download(): ?array
    {
        try {
            $response = Http::timeout(10)->retry(2, 300)->get(self::KEYS_URL);
        } catch (Throwable) {
            return null;
        }
        $set = $response->json();
        if (! is_array($set) || empty($set['keys'])) {
            return null;
        }
        $seconds = preg_match('/max-age=(\d+)/', (string) $response->header('Cache-Control'), $m) ? (int) $m[1] : 3600;
        Cache::put(self::CACHE, $set, max(300, min($seconds, 86400)));

        return $set;
    }
}
