<!doctype html>
<html lang="es" class="scroll-smooth">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#6D28D9">
    <meta name="description" content="Cotizaciones del Estado y ofertas de empleo que coinciden con lo que buscas, cada mañana a las 8:00 en tu correo, Telegram o celular.">
    <title>NEOESTADO · Cotizaciones del Estado y empleos, cada mañana</title>
    <link rel="icon" href="{{ asset('logo.png') }}">
    @vite('resources/css/app.css')
</head>
<body class="min-h-screen bg-slate-50 text-slate-900 antialiased">
@php
    $precio = $currency.' '.rtrim(rtrim(number_format($price, 2, '.', ''), '0'), '.');
    $pasos = [
        ['wallet', 'Yapea o plinea', $phoneShown
            ? 'Envía '.$precio.' al <b class="whitespace-nowrap">'.$phoneShown.'</b>'.($holder ? ' (a nombre de '.e($holder).')' : '').'.'
            : 'Envía '.$precio.' por Yape o Plin al número de NEOESTADO.'],
        ['camera', 'Manda tu captura', 'Por WhatsApp, con tu <b>nombre</b>, tu <b>correo</b> y tu <b>número de celular</b>.'],
        ['user-check', 'Te registramos', 'Te llega un correo de bienvenida. Te recomendamos usar el <b>correo de tu celular</b> (tu Gmail): así lo ves al instante.'],
        ['search', 'Dinos qué buscar', 'Tus palabras clave, tus regiones y, si quieres, empleos con un sueldo mínimo. Luego lo cambias tú desde la app.'],
        ['send', 'Recíbelo cada mañana', 'A las <b>8:00</b> en tu correo, y sin costo adicional en <b>Telegram</b> o en la <b>app de Android</b>.'],
    ];
@endphp

{{-- Barra superior --}}
<header class="sticky top-0 z-20 border-b border-slate-200/80 bg-white/90 backdrop-blur">
    <div class="mx-auto flex h-16 max-w-5xl items-center gap-3 px-4">
        <img src="{{ asset('logo.png') }}" alt="" width="36" height="36" class="h-9 w-9 rounded-lg" onerror="this.remove()">
        <div class="leading-tight">
            <div class="font-semibold tracking-tight text-slate-900">NEOESTADO</div>
            <div class="text-xs text-slate-500">Compras públicas y empleo</div>
        </div>
        <nav class="ml-auto flex items-center gap-1 text-sm">
            <a href="#pasos" class="hidden rounded-lg px-3 py-2 font-medium text-slate-600 hover:bg-slate-100 sm:inline-block">Cómo funciona</a>
            <a href="#ventajas" class="hidden rounded-lg px-3 py-2 font-medium text-slate-600 hover:bg-slate-100 sm:inline-block">Ventajas</a>
            <a href="#pasos" class="btn btn-primary">Suscribirme</a>
        </nav>
    </div>
</header>

<main>
    {{-- Portada --}}
    <section class="bg-gradient-to-b from-marca-50 to-slate-50">
        <div class="mx-auto grid max-w-5xl items-center gap-10 px-4 py-12 md:grid-cols-2 md:py-16">
            <div>
                <span class="inline-flex items-center gap-1.5 rounded-full bg-white px-3 py-1 text-xs font-medium text-marca-800 shadow-sm ring-1 ring-marca-200">
                    <x-icon name="clock" class="h-3.5 w-3.5" /> Todos los días a las 8:00
                </span>
                <h1 class="mt-4 text-3xl font-bold tracking-tight text-marca-950 sm:text-4xl">
                    Las cotizaciones del Estado y los empleos que te interesan, sin buscar.
                </h1>
                <p class="mt-4 text-base leading-7 text-slate-600">
                    NEOESTADO revisa por ti los portales públicos y cada mañana te manda <b>solo lo que coincide</b> con tus palabras clave y tus regiones:
                    lo nuevo marcado y lo que está por cerrar, con el enlace directo a la fuente oficial.
                </p>
                <div class="mt-6 flex flex-wrap items-center gap-3">
                    <a href="#pasos" class="btn btn-primary h-11 px-5 text-base">Quiero suscribirme</a>
                    <span class="text-sm text-slate-600"><b class="text-2xl font-bold text-marca-800">{{ $precio }}</b> cada {{ $days }} días</span>
                </div>
                @if (config('panel.trial_days') > 0)
                    <p class="mt-3 text-sm text-slate-600">¿Quieres probar antes? <a href="{{ route('app.download') }}" class="font-semibold text-marca-700 hover:underline">Crea tu cuenta en la app y úsala {{ config('panel.trial_days') }} días gratis</a>.</p>
                @endif
                <div class="mt-5 flex flex-wrap gap-2 text-xs font-medium">
                    <span class="inline-flex items-center gap-1 rounded-full bg-white px-2.5 py-1 text-slate-700 ring-1 ring-slate-200"><x-icon name="mail" class="h-3.5 w-3.5 text-marca-700" /> Correo</span>
                    <span class="inline-flex items-center gap-1 rounded-full bg-white px-2.5 py-1 text-slate-700 ring-1 ring-slate-200"><x-icon name="send" class="h-3.5 w-3.5 text-sky-600" /> Telegram</span>
                    <span class="inline-flex items-center gap-1 rounded-full bg-white px-2.5 py-1 text-slate-700 ring-1 ring-slate-200"><x-icon name="phone" class="h-3.5 w-3.5 text-emerald-600" /> App Android</span>
                </div>
            </div>

            {{-- Diagrama: de los portales a tu celular --}}
            <figure class="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
                <figcaption class="mb-4 text-center text-xs font-semibold uppercase tracking-wide text-slate-500">Así trabaja cada mañana</figcaption>
                <div class="grid grid-cols-[1fr_auto_1fr_auto_1fr] items-center gap-2 text-center">
                    <div class="space-y-2">
                        @foreach (['SEACE', 'Empleos Perú', 'SERVIR'] as $portal)
                            <div class="flex items-center justify-center gap-1 rounded-lg bg-slate-100 px-2 py-2 text-[11px] font-semibold text-slate-700">
                                <x-icon name="building" class="h-3.5 w-3.5 text-slate-500" /> {{ $portal }}
                            </div>
                        @endforeach
                        <p class="text-[11px] text-slate-500">Portales públicos</p>
                    </div>
                    <svg viewBox="0 0 24 24" class="h-6 w-6 text-marca-300" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
                    <div>
                        <div class="mx-auto flex h-20 w-20 items-center justify-center rounded-2xl bg-marca-700 shadow-lg shadow-marca-200">
                            <x-icon name="filter" class="h-9 w-9 text-white" />
                        </div>
                        <p class="mt-2 text-[11px] font-semibold text-marca-900">NEOESTADO filtra</p>
                        <p class="text-[11px] text-slate-500">con tus palabras y regiones</p>
                    </div>
                    <svg viewBox="0 0 24 24" class="h-6 w-6 text-marca-300" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
                    <div class="space-y-2">
                        <div class="flex items-center justify-center gap-1 rounded-lg bg-marca-50 px-2 py-2 text-[11px] font-semibold text-marca-800"><x-icon name="mail" class="h-3.5 w-3.5" /> Correo</div>
                        <div class="flex items-center justify-center gap-1 rounded-lg bg-sky-50 px-2 py-2 text-[11px] font-semibold text-sky-800"><x-icon name="send" class="h-3.5 w-3.5" /> Telegram</div>
                        <div class="flex items-center justify-center gap-1 rounded-lg bg-emerald-50 px-2 py-2 text-[11px] font-semibold text-emerald-800"><x-icon name="phone" class="h-3.5 w-3.5" /> App</div>
                        <p class="text-[11px] text-slate-500">Lo recibes tú</p>
                    </div>
                </div>
                <div class="mt-5 rounded-xl bg-slate-50 p-3 text-xs leading-5 text-slate-600">
                    <b class="text-slate-800">Ejemplo:</b> eliges <span class="rounded bg-white px-1.5 py-0.5 font-medium ring-1 ring-slate-200">cemento</span>
                    <span class="rounded bg-white px-1.5 py-0.5 font-medium ring-1 ring-slate-200">computadora</span> en
                    <span class="rounded bg-white px-1.5 py-0.5 font-medium ring-1 ring-slate-200">Cusco</span> y cada mañana ves solo esas cotizaciones, con su fecha de cierre.
                </div>
            </figure>
        </div>
    </section>

    {{-- Pasos para suscribirse --}}
    <section id="pasos" class="mx-auto max-w-5xl scroll-mt-20 px-4 py-14">
        <div class="text-center">
            <p class="text-sm font-semibold text-marca-700">Suscribirte toma 5 minutos</p>
            <h2 class="mt-1 text-2xl font-bold tracking-tight text-marca-950 sm:text-3xl">¿Cómo me suscribo?</h2>
        </div>

        <ol class="relative mt-10 grid gap-6 md:grid-cols-5 md:gap-4">
            {{-- línea que une los pasos (computadora) --}}
            <div class="absolute left-[10%] right-[10%] top-7 hidden h-0.5 bg-gradient-to-r from-marca-200 via-marca-300 to-marca-200 md:block" aria-hidden="true"></div>
            @foreach ($pasos as $i => [$icono, $titulo, $texto])
                <li class="relative flex gap-4 md:flex-col md:items-center md:text-center">
                    {{-- línea que une los pasos (celular) --}}
                    @unless ($loop->last)
                        <div class="absolute left-7 top-14 bottom-[-1.5rem] w-0.5 bg-marca-200 md:hidden" aria-hidden="true"></div>
                    @endunless
                    <div class="relative flex h-14 w-14 flex-none items-center justify-center rounded-2xl bg-marca-700 text-white shadow-md shadow-marca-200 ring-4 ring-slate-50">
                        <x-icon :name="$icono" class="h-6 w-6" />
                        <span class="absolute -right-1.5 -top-1.5 flex h-6 w-6 items-center justify-center rounded-full bg-white text-xs font-bold text-marca-800 ring-2 ring-marca-200">{{ $i + 1 }}</span>
                    </div>
                    <div class="pt-1 md:pt-0">
                        <h3 class="font-semibold text-slate-900">{{ $titulo }}</h3>
                        <p class="mt-1 text-sm leading-6 text-slate-600">{!! $texto !!}</p>
                    </div>
                </li>
            @endforeach
        </ol>

        {{-- Pago y envío de la captura --}}
        <div class="mt-12 grid gap-4 md:grid-cols-2">
            <div class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm">
                <h3 class="flex items-center gap-2 font-semibold text-slate-900"><x-icon name="wallet" class="h-5 w-5 text-marca-700" /> 1 · Paga con Yape o Plin</h3>
                <div class="mt-4 flex items-center gap-3">
                    <span class="rounded-lg bg-[#742284] px-3 py-1.5 text-sm font-bold text-white">Yape</span>
                    <span class="rounded-lg bg-[#00B8B0] px-3 py-1.5 text-sm font-bold text-white">Plin</span>
                    @if ($phoneShown)
                        <span class="ml-auto text-right">
                            <span class="block text-xl font-bold tracking-wide text-slate-900">{{ $phoneShown }}</span>
                            @if ($holder)<span class="block text-xs text-slate-500">{{ $holder }}</span>@endif
                        </span>
                    @endif
                </div>
                <p class="mt-4 text-sm text-slate-600"><b>{{ $precio }}</b> por {{ $days }} días de servicio. Cuando se acerque la fecha te avisamos para renovar.</p>
            </div>
            <div class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm">
                <h3 class="flex items-center gap-2 font-semibold text-slate-900"><x-icon name="camera" class="h-5 w-5 text-marca-700" /> 2 · Envía la captura con tus datos</h3>
                <ul class="mt-4 space-y-2 text-sm text-slate-700">
                    <li class="flex items-center gap-2"><x-icon name="check" class="text-emerald-600" /> Captura de pantalla del pago</li>
                    <li class="flex items-center gap-2"><x-icon name="check" class="text-emerald-600" /> Nombre completo</li>
                    <li class="flex items-center gap-2"><x-icon name="check" class="text-emerald-600" /> Correo electrónico <span class="text-xs text-slate-500">(mejor el de tu celular)</span></li>
                    <li class="flex items-center gap-2"><x-icon name="check" class="text-emerald-600" /> Número de celular</li>
                </ul>
                @if ($whatsapp)
                    <a href="{{ $whatsapp }}" target="_blank" rel="noopener" class="btn mt-5 w-full bg-[#25D366] text-white hover:bg-[#1EBE5A]">
                        <x-icon name="message" /> Enviar por WhatsApp
                    </a>
                @endif
            </div>
        </div>
    </section>

    {{-- Qué puedes elegir --}}
    <section class="border-y border-slate-200 bg-white">
        <div class="mx-auto max-w-5xl px-4 py-14">
            <div class="text-center">
                <p class="text-sm font-semibold text-marca-700">Paso 4</p>
                <h2 class="mt-1 text-2xl font-bold tracking-tight text-marca-950 sm:text-3xl">¿Qué me piden para empezar?</h2>
                <p class="mx-auto mt-2 max-w-2xl text-sm text-slate-600">Al registrarte nos dices qué buscar. Después lo cambias tú cuando quieras desde la app, sin pedírselo a nadie.</p>
            </div>
            <div class="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
                @foreach ([
                    ['tag', 'Palabras clave', 'Hasta '.$limits['keywords'], 'Lo que vendes o haces: cemento, computadora, mantenimiento…'],
                    ['map-pin', 'Regiones', 'Hasta '.$limits['regions'], 'Dónde quieres trabajar: Cusco, Apurímac, Lima…'],
                    ['building', 'Entidades', 'Hasta '.$limits['entities'], 'Opcional: municipalidades u hospitales que quieras seguir de cerca.'],
                    ['briefcase', 'Empleos', 'Hasta '.$limits['job_keywords'].' palabras y '.$limits['job_regions'].' regiones', 'Opcional: ofertas del sector público y privado, con el sueldo mínimo que quieras.'],
                ] as [$icono, $titulo, $tope, $texto])
                    <div class="rounded-2xl border border-slate-200 p-5">
                        <div class="flex h-10 w-10 items-center justify-center rounded-xl bg-marca-50 text-marca-700"><x-icon :name="$icono" class="h-5 w-5" /></div>
                        <h3 class="mt-3 font-semibold text-slate-900">{{ $titulo }}</h3>
                        <p class="text-sm font-semibold text-marca-700">{{ $tope }}</p>
                        <p class="mt-1 text-sm leading-6 text-slate-600">{{ $texto }}</p>
                    </div>
                @endforeach
            </div>
            <p class="mt-6 flex items-center justify-center gap-2 text-center text-sm text-slate-600">
                <x-icon name="refresh" class="text-marca-700" /> ¿Cambiaste de rubro o de región? Lo actualizas en la app y desde el día siguiente recibes lo nuevo.
            </p>
        </div>
    </section>

    {{-- Cómo lo recibes --}}
    <section class="mx-auto max-w-5xl px-4 py-14">
        <div class="text-center">
            <p class="text-sm font-semibold text-marca-700">Paso 5</p>
            <h2 class="mt-1 text-2xl font-bold tracking-tight text-marca-950 sm:text-3xl">Recíbelo donde prefieras</h2>
            <p class="mt-2 text-sm text-slate-600">Los tres vienen incluidos: sin costo adicional.</p>
        </div>
        <div class="mt-10 grid gap-4 md:grid-cols-3">
            <div class="rounded-2xl border border-slate-200 bg-white p-6 text-center shadow-sm">
                <div class="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-marca-50 text-marca-700"><x-icon name="mail" class="h-7 w-7" /></div>
                <h3 class="mt-3 font-semibold">Correo</h3>
                <p class="mt-1 text-sm leading-6 text-slate-600">Un informe ordenado cada mañana a las 8:00, con lo nuevo marcado y los procesos que cierran pronto.</p>
            </div>
            <div class="rounded-2xl border border-slate-200 bg-white p-6 text-center shadow-sm">
                <div class="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-sky-50 text-sky-600"><x-icon name="send" class="h-7 w-7" /></div>
                <h3 class="mt-3 font-semibold">Telegram</h3>
                <p class="mt-1 text-sm leading-6 text-slate-600">Un resumen corto en tu chat. Lo activas con un toque desde el enlace que viene en tu correo.</p>
                @if ($telegram)<p class="mt-2 text-xs text-slate-500">Bot oficial: <span class="font-medium text-sky-700">{{ '@'.$telegram }}</span></p>@endif
            </div>
            <div class="rounded-2xl border border-slate-200 bg-white p-6 text-center shadow-sm">
                <div class="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-emerald-50 text-emerald-600"><x-icon name="phone" class="h-7 w-7" /></div>
                <h3 class="mt-3 font-semibold">App de Android</h3>
                <p class="mt-1 text-sm leading-6 text-slate-600">Tus oportunidades a la mano, avisos de lo nuevo y tus preferencias para cambiarlas cuando quieras.</p>
                <a href="{{ route('app.download') }}" class="btn btn-secondary mt-4"><x-icon name="download" /> {{ $apkAvailable ? 'Descargar el APK' : 'Ver la app' }}</a>
            </div>
        </div>
    </section>

    {{-- Ventajas --}}
    <section id="ventajas" class="scroll-mt-20 bg-marca-950 text-white">
        <div class="mx-auto max-w-5xl px-4 py-14">
            <h2 class="text-center text-2xl font-bold tracking-tight sm:text-3xl">¿Por qué NEOESTADO?</h2>
            <div class="mt-10 grid gap-x-8 gap-y-6 sm:grid-cols-2 lg:grid-cols-3">
                @foreach ([
                    ['clock', 'Ahorras horas', 'Ya no tienes que entrar a cada portal todos los días: lo revisamos por ti.'],
                    ['filter', 'Solo lo que te sirve', 'Nada de listas eternas: ves lo que coincide con tus palabras clave y regiones.'],
                    ['zap', 'Llegas primero', 'Lo nuevo viene marcado y te avisamos de lo que cierra en 2 días o menos.'],
                    ['link', 'Directo a la fuente', 'Cada proceso trae su enlace al portal oficial para revisar bases y plazos.'],
                    ['refresh', 'Tú tienes el control', 'Cambias palabras, regiones o empleos desde la app cuando quieras.'],
                    ['coins', 'Precio accesible', $precio.' cada '.$days.' días, con correo, Telegram y app incluidos.'],
                ] as [$icono, $titulo, $texto])
                    <div class="flex gap-3">
                        <div class="flex h-10 w-10 flex-none items-center justify-center rounded-xl bg-white/10 text-marca-200"><x-icon :name="$icono" class="h-5 w-5" /></div>
                        <div>
                            <h3 class="font-semibold">{{ $titulo }}</h3>
                            <p class="mt-1 text-sm leading-6 text-marca-100/80">{{ $texto }}</p>
                        </div>
                    </div>
                @endforeach
            </div>
            <div class="mt-10 text-center">
                <a href="#pasos" class="btn h-11 bg-white px-6 text-base text-marca-900 hover:bg-marca-50">Quiero suscribirme</a>
            </div>
        </div>
    </section>

    {{-- Preguntas frecuentes --}}
    <section class="mx-auto max-w-3xl px-4 py-14">
        <h2 class="text-center text-2xl font-bold tracking-tight text-marca-950">Preguntas frecuentes</h2>
        <div class="mt-8 divide-y divide-slate-200 rounded-2xl border border-slate-200 bg-white">
            @foreach ([
                ['¿Cuánto demora en activarse?', 'En cuanto registramos tu pago te llega el correo de bienvenida y tu primer informe, normalmente en minutos.'],
                ['¿Puedo cambiar lo que busco?', 'Sí, desde la app de Android: palabras clave, regiones, entidades, empleos y sueldo mínimo. Desde el día siguiente recibes lo nuevo.'],
                ['¿Cuántas palabras clave puedo poner?', 'Hasta '.$limits['keywords'].' palabras clave y '.$limits['regions'].' regiones para cotizaciones, '.$limits['entities'].' entidades, y para empleos hasta '.$limits['job_keywords'].' palabras y '.$limits['job_regions'].' regiones.'],
                ['¿Telegram o la app cuestan aparte?', 'No. El correo, Telegram y la app vienen incluidos en tu suscripción.'],
                ['Tengo iPhone, ¿puedo usarlo?', 'Sí: recibes el informe por correo y por Telegram. La app por ahora es solo para Android.'],
                ['¿Qué pasa cuando se vence?', 'Te avisamos unos días antes. Renuevas con otro Yape o Plin y sigues recibiendo sin perder tus preferencias.'],
            ] as [$pregunta, $respuesta])
                <details class="group px-5 py-4">
                    <summary class="flex cursor-pointer list-none items-center justify-between gap-4 font-medium text-slate-900">
                        {{ $pregunta }}
                        <x-icon name="plus" class="text-marca-700 transition group-open:rotate-45" />
                    </summary>
                    <p class="mt-2 text-sm leading-6 text-slate-600">{{ $respuesta }}</p>
                </details>
            @endforeach
        </div>
    </section>
</main>

<footer class="border-t border-slate-200 bg-white">
    <div class="mx-auto max-w-5xl px-4 py-8 text-xs leading-5 text-slate-500">
        <p>NEOESTADO es un servicio privado e independiente: no es una entidad del Estado ni representa a ningún organismo público. La información de la app proviene de tres sistemas oficiales: SEACE (OECE), Empleos Perú (MTPE) y Talento Perú (SERVIR); revisa siempre las bases y plazos en la fuente antes de cotizar o postular.</p>
        <p class="mt-3 flex flex-wrap gap-x-4 gap-y-1">
            <a href="{{ route('app.download') }}" class="hover:text-marca-700">App de Android</a>
            <a href="{{ route('privacy') }}" class="hover:text-marca-700">Privacidad</a>
            <a href="{{ route('terms') }}" class="hover:text-marca-700">Términos</a>
            <a href="{{ route('login') }}" class="ml-auto hover:text-marca-700">Administración</a>
        </p>
    </div>
</footer>
</body>
</html>
