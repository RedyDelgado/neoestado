@extends('layouts.app')
@section('title', 'Descargar la app')
@section('marca', 'NEOESTADO')
@section('lema', 'Compras públicas y empleo')

@section('content')
    <div class="mx-auto mt-4 max-w-md rounded-2xl border border-slate-200 bg-white p-6 text-center shadow-sm">
        <img src="{{ asset('logo.png') }}" alt="NEOESTADO" class="mx-auto h-36 w-36">
        <h1 class="mt-2 text-xl font-semibold text-marca-950">La app de NEOESTADO</h1>
        <p class="mt-1 text-sm text-slate-500">Tus cotizaciones del Estado y ofertas de empleo, cada mañana en el celular.</p>

        @if ($disponible)
            <a href="{{ route('app.apk') }}" class="mt-5 block w-full rounded-xl bg-marca-700 px-4 py-3 text-base font-semibold text-white hover:bg-marca-800">
                Descargar para Android
            </a>
            <p class="mt-2 text-xs text-slate-500">Archivo NEOESTADO.apk · {{ $tamano }} MB · actualizado el {{ $fecha }}</p>
        @else
            <p class="mt-5 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-800">La app estará disponible muy pronto.</p>
        @endif
    </div>

    <div class="mx-auto mt-4 max-w-md rounded-2xl border border-slate-200 bg-white p-6 shadow-sm">
        <h2 class="font-semibold text-marca-950">¿Qué es NEOESTADO?</h2>
        <p class="mt-2 text-sm text-slate-700">Cada mañana revisa los portales públicos del Estado peruano —las contrataciones del SEACE y las ofertas de empleo del MTPE y SERVIR— y te muestra solo lo que coincide con tus palabras clave, regiones y entidades.</p>
        <p class="mt-2 text-sm text-slate-700">Sirve para que proveedores locales, pequeñas empresas y profesionales no pierdan oportunidades por no poder revisar los portales todos los días.</p>
        <div class="mt-3 rounded-xl border border-marca-200 bg-marca-50 px-4 py-3 text-sm text-marca-950">
            <b>Sin fines de lucro.</b> El aporte de cada suscriptor se usa únicamente para el mantenimiento del sistema y el pago de los servicios básicos: el servidor, el correo de envío y la conexión.
        </div>
        <p class="mt-3 text-xs text-slate-500">NEOESTADO es un servicio privado e independiente: no es una entidad del Estado ni representa a ningún organismo público. Revisa siempre las bases y plazos en el portal oficial antes de cotizar o postular.</p>
        <p class="mt-3 text-xs font-semibold text-slate-600">Fuentes oficiales</p>
        <ul class="mt-1 space-y-1 text-xs text-slate-500">
            <li>SEACE, oportunidades de negocio (OECE): <a class="break-words text-marca-700 underline" href="https://www.gob.pe/703-acceder-a-oportunidades-de-negocio-con-el-estado" rel="noopener" target="_blank">gob.pe/703-acceder-a-oportunidades-de-negocio-con-el-estado</a></li>
            <li>SEACE, contrataciones menores (OECE): <a class="break-words text-marca-700 underline" href="https://www.gob.pe/7505-consultar-los-buscadores-publicos-del-sistema-electronico-de-contrataciones-del-estado-seace" rel="noopener" target="_blank">gob.pe/7505-consultar-los-buscadores-publicos-del-seace</a></li>
            <li>Empleos Perú (MTPE): <a class="break-words text-marca-700 underline" href="https://www.gob.pe/23475-buscar-trabajo-en-el-portal-empleos-peru" rel="noopener" target="_blank">gob.pe/23475-buscar-trabajo-en-el-portal-empleos-peru</a></li>
            <li>Talento Perú (SERVIR): <a class="break-words text-marca-700 underline" href="https://www.gob.pe/talentoperu" rel="noopener" target="_blank">gob.pe/talentoperu</a></li>
        </ul>
        <p class="mt-2 text-xs text-slate-500">En la app, cada aviso abre su publicación original en el portal de la entidad. Algunos de esos portales no abren desde fuera del Perú.</p>
    </div>

    <div class="mx-auto mt-4 max-w-md rounded-2xl border border-slate-200 bg-white p-6 shadow-sm">
        <h2 class="font-semibold text-marca-950">Cómo instalarla</h2>
        <ol class="mt-3 list-decimal space-y-2 pl-5 text-sm text-slate-700">
            <li>Abre esta página desde tu celular Android y toca <b>Descargar para Android</b>.</li>
            <li>Si el navegador avisa que el archivo puede ser dañino, toca <b>Descargar de todas formas</b>: la app viene de NEOESTADO, no de Play Store.</li>
            <li>Abre el archivo descargado. La primera vez Android pide <b>permitir instalar apps de esta fuente</b>: actívalo y vuelve atrás.</li>
            <li>Toca <b>Instalar</b> y luego <b>Abrir</b>.</li>
            @if (config('panel.trial_days') > 0)
                <li>¿Eres nuevo? Toca <b>Continuar con Google</b>, elige tu Gmail y prueba <b>{{ config('panel.trial_days') }} días gratis</b>. Si ya eres suscriptor, entra con el <b>correo con el que te registraste</b> (si no es de Google, toca <b>Usar otro correo</b> y te llega un código).</li>
            @else
                <li>Entra con el <b>mismo correo con el que te registraste</b>: te llega un código de 6 dígitos a ese correo.</li>
            @endif
        </ol>
        <div class="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-900">
            <b>¿Sale «No se instaló la app»?</b> Tu celular ya tiene otra copia de NEOESTADO (de Google Play o una versión anterior) firmada de otra forma, y Android no deja instalar encima.
            Ve a <b>Ajustes → Aplicaciones → NEOESTADO → Desinstalar</b>, y vuelve a abrir el archivo descargado. Tus palabras clave y regiones no se pierden: están guardadas en tu cuenta.
            Si aún falla, borra el archivo, descárgalo de nuevo y revisa que tengas espacio libre.
        </div>
        <p class="mt-4 text-xs text-slate-500">Para iPhone la app aún no está disponible; sigue recibiendo tu informe por correo.</p>
    </div>
@endsection
