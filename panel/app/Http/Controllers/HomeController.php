<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\View\View;

/** Portada pública (neoestado.com): cómo suscribirse y qué recibe el cliente. El administrador va a su panel. */
class HomeController extends Controller
{
    public function __invoke(): View|RedirectResponse
    {
        if (auth()->check() && request()->routeIs('home')) {
            return redirect()->route('subscribers.index');
        }

        $phone = preg_replace('/\D+/', '', (string) config('panel.contact.phone'));

        return view('home', [
            'price' => config('panel.price'),
            'days' => config('panel.days'),
            'currency' => config('panel.currency'),
            'limits' => config('panel.limits'),
            'phone' => $phone,
            'phoneShown' => $phone !== '' ? trim(chunk_split($phone, 3, ' ')) : null,
            'holder' => config('panel.contact.holder'),
            'whatsapp' => $phone !== ''
                ? 'https://wa.me/51'.$phone.'?text='.rawurlencode("Hola, quiero suscribirme a NEOESTADO. Adjunto mi captura de pago.\nNombre: \nCorreo: \nCelular: ")
                : null,
            'telegram' => config('panel.telegram.username'),
            'apkAvailable' => is_file((string) config('panel.app.apk_path')),
        ]);
    }
}
