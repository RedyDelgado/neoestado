<?php

namespace App\Http\Controllers\Api\App;

use App\Http\Controllers\Controller;
use App\Http\Resources\AppAccountResource;
use App\Mail\AppLoginCodeMail;
use App\Models\AppLoginCode;
use App\Models\Subscriber;
use App\Support\GoogleIdToken;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use RuntimeException;
use Throwable;

/** Ingreso a la app móvil con el correo registrado, y registro de quien es nuevo (con su prueba gratis). */
class AuthController extends Controller
{
    private const NOT_REGISTERED = 'Ese correo no está registrado en NEOESTADO. Escríbenos para suscribirte.';

    /** Paso 1: le envía un código de 6 dígitos a su correo. */
    public function requestCode(Request $request): JsonResponse
    {
        $data = $request->validate(['email' => ['required', 'email:rfc', 'max:120']]);
        $email = Str::lower(trim($data['email']));
        $subscriber = Subscriber::findByEmail($email);
        if (! $subscriber) {
            return $this->notRegistered();
        }

        return $this->sendCode($email, $subscriber);
    }

    /** Registro: le envía el código al correo; la cuenta se crea recién cuando lo escribe. Si ya tenía cuenta, entra a esa. */
    public function requestRegistrationCode(Request $request): JsonResponse
    {
        $data = $request->validate(['email' => ['required', 'email:rfc', 'max:120'], 'name' => ['required', 'string', 'max:60']]);
        $email = Str::lower(trim($data['email']));
        $subscriber = Subscriber::findByEmail($email);
        if (! $subscriber && ! $this->registrationOpen()) {
            return $this->notRegistered();
        }

        return $this->sendCode($email, $subscriber, $data['name']);
    }

    private function sendCode(string $email, ?Subscriber $subscriber, ?string $name = null): JsonResponse
    {
        $minutes = config('panel.app.code_minutes');
        $review = $this->reviewCode($email);
        $code = $review ?? str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        AppLoginCode::where('email', $email)->delete(); // solo vale el último código pedido
        AppLoginCode::create([
            'subscriber_id' => $subscriber?->id, 'email' => $email, 'name' => $name, 'code_hash' => Hash::make($code), 'expires_at' => now()->addMinutes($minutes),
        ]);
        if ($review !== null) {
            // cuenta de revisión de Google Play: el código es fijo y no se envía correo
            return response()->json(['message' => "Escribe el código de revisión. Vence en {$minutes} minutos.", 'minutes' => $minutes]);
        }
        try {
            Mail::to($email)->send(new AppLoginCodeMail($code, $minutes));
        } catch (Throwable $e) {
            Log::error('No se pudo enviar el código de la app', ['error' => $e->getMessage()]);

            return response()->json(['message' => 'No pudimos enviarte el código ahora. Inténtalo en unos minutos.'], 503);
        }

        return response()->json(['message' => "Te enviamos un código a {$email}. Vence en {$minutes} minutos.", 'minutes' => $minutes]);
    }

    /** Paso 2: con el código correcto recibe su token de la app. */
    public function verifyCode(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email:rfc', 'max:120'],
            'code' => ['required', 'digits:6'],
            'device' => ['nullable', 'string', 'max:60'],
        ]);
        $login = AppLoginCode::where('email', Str::lower(trim($data['email'])))->latest('id')->first();
        if (! $login || $login->expires_at->isPast() || $login->attempts >= AppLoginCode::MAX_ATTEMPTS) {
            $login?->delete();

            return response()->json(['message' => 'El código venció. Pide uno nuevo.'], 422);
        }
        if (! Hash::check($data['code'], $login->code_hash)) {
            $login->increment('attempts');

            return response()->json(['message' => 'El código no es correcto.'], 422);
        }
        if (AppLoginCode::whereKey($login->id)->delete() === 0) { // el mismo código enviado dos veces a la vez: solo vale una
            return response()->json(['message' => 'El código venció. Pide uno nuevo.'], 422);
        }
        $subscriber = $login->subscriber ?? Subscriber::findByEmail($login->email) ?? Subscriber::registerFromApp($login->email, $login->name);

        return $this->issueToken($subscriber, $data['device'] ?? null);
    }

    /** Ingreso con Google: la app manda el ID token de Google Sign-In y aquí se comprueba con Google. */
    public function google(Request $request): JsonResponse
    {
        $data = $request->validate(['id_token' => ['required', 'string', 'max:4096'], 'device' => ['nullable', 'string', 'max:60'],
            'register' => ['sometimes', 'boolean'], 'name' => ['nullable', 'string', 'max:120']]);
        if (! config('panel.app.google_client_ids')) {
            return response()->json(['message' => 'El ingreso con Google aún no está activado. Entra con el código por correo.'], 503);
        }
        try {
            $email = GoogleIdToken::email($data['id_token']);
        } catch (RuntimeException) {
            return response()->json(['message' => 'Google no respondió. Inténtalo de nuevo.'], 503);
        }
        if (! $email) {
            return response()->json(['message' => 'No se pudo comprobar tu cuenta de Google.'], 401);
        }
        $subscriber = Subscriber::findByEmail($email);
        if (! $subscriber && $request->boolean('register') && $this->registrationOpen()) {
            $subscriber = Subscriber::registerFromApp($email, $data['name'] ?? null);
        }
        if (! $subscriber) {
            return $this->notRegistered();
        }

        return $this->issueToken($subscriber, $data['device'] ?? null);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(null, 204);
    }

    /**
     * Código fijo de la cuenta de revisión de Google Play (APP_REVIEW_EMAIL y APP_REVIEW_CODE), solo para ese correo.
     */
    private function reviewCode(string $email): ?string
    {
        $reviewEmail = Str::lower(trim((string) config('panel.app.review.email')));
        $reviewCode = (string) config('panel.app.review.code');

        return $reviewEmail !== '' && preg_match('/^\d{6}$/', $reviewCode) && hash_equals($reviewEmail, $email) ? $reviewCode : null;
    }

    private function registrationOpen(): bool
    {
        return config('panel.trial_days') > 0;
    }

    /** can_register: la app nueva ofrece crear la cuenta; las versiones anteriores solo muestran el mensaje. */
    private function notRegistered(): JsonResponse
    {
        return response()->json(['message' => self::NOT_REGISTERED, 'can_register' => $this->registrationOpen()], 404);
    }

    private function issueToken(Subscriber $subscriber, ?string $device): JsonResponse
    {
        $token = $subscriber->createToken($device ?: 'app', ['app'])->plainTextToken;

        return response()->json(['token' => $token, 'account' => new AppAccountResource($subscriber)]);
    }
}
