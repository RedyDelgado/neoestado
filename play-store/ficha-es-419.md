# Ficha de Google Play (es-419)

Corrige el rechazo del 25/12/2026 («El enlace de la fuente no funciona o no se puede acceder a él»). Los portales del SEACE,
Empleos Perú y Talento Perú responden desde el Perú, pero dan error 403 o no contestan desde muchos otros países, y lo más
probable es que el revisor los abriera desde fuera. Por eso la ficha enlaza la página de **gob.pe** que presenta cada portal y
nombra los portales sin su dirección. No vuelvas a poner aquí direcciones de `seace.gob.pe`, `empleosperu.gob.pe` ni `servir.gob.pe`.

La 1.5.1 fue rechazada (correo del 29/12/2026, «Insufficient Sources Provided»): la app mostraba a algunas cuentas, también a la del
revisor, una fuente que la ficha no citaba. Desde entonces la app muestra a TODAS las cuentas solo estas cuatro fuentes. Antes de enviar
esta ficha, el panel con ese cambio tiene que estar publicado. Si el bot suma un portal, agrégalo aquí, en `app/lib/widgets.dart` y en la web antes de publicar.
Pegar en Play Console → *Presencia en la tienda → Ficha principal*. Sirve para la 1.5.1 (10): el cambio está en el servidor.
Enlaces comprobados el 25/12/2026 desde el Perú y desde otros países (check-host.net): repite la prueba antes de enviar.
Si la rechazan otra vez: [apelacion.md](apelacion.md).

## Nombre de la app (máx. 30)

```
NEOESTADO
```

(Se dejó así a propósito: sin «SEACE» ni «Estado» en el título.)

## Descripción breve (máx. 80)

```
App privada (no es del Estado): avisos de cotizaciones SEACE y empleo público
```

## Descripción completa (máx. 4000)

```
AVISO: NEOESTADO es una app privada e independiente. NO es una entidad del Estado, NO representa a ningún organismo público y no está afiliada ni autorizada por el OECE, el MTPE ni SERVIR. Solo reúne información que esas entidades publican en sus portales oficiales.

FUENTES OFICIALES DE LA INFORMACIÓN
La información del Estado que muestra la app sale de estos cuatro portales oficiales. Cada enlace abre la página del portal en gob.pe, la plataforma oficial del Estado peruano:

1. SEACE, Oportunidades de negocio (licitaciones, concursos y subastas). Entidad: Organismo Especializado para las Contrataciones Públicas Eficientes, OECE.
https://www.gob.pe/703-acceder-a-oportunidades-de-negocio-con-el-estado

2. SEACE, Buscador público de contratos menores (cotizaciones de hasta 8 UIT). Entidad: OECE.
https://www.gob.pe/7505-consultar-los-buscadores-publicos-del-sistema-electronico-de-contrataciones-del-estado-seace

3. Empleos Perú (ofertas de empleo). Entidad: Ministerio de Trabajo y Promoción del Empleo, MTPE.
https://www.gob.pe/23475-buscar-trabajo-en-el-portal-empleos-peru

4. Talento Perú (ofertas de empleo público). Entidad: Autoridad Nacional del Servicio Civil, SERVIR.
https://www.gob.pe/talentoperu

Páginas institucionales de esas entidades:
https://www.gob.pe/oece
https://www.gob.pe/mtpe
https://www.gob.pe/servir

En la app, cada aviso indica su fuente y abre la publicación original en el portal de la entidad. Algunos de esos portales no abren desde fuera del Perú. Confirma siempre los datos, bases y plazos en la fuente oficial antes de postular o presentar una cotización.

QUÉ HACE NEOESTADO
NEOESTADO te avisa cada mañana de las oportunidades publicadas en los portales indicados arriba que coinciden con lo que buscas.

Qué recibes
• Cotizaciones y contrataciones menores publicadas en el SEACE, filtradas por tus palabras clave y tus regiones.
• Ofertas de empleo de Empleos Perú (MTPE) y Talento Perú (SERVIR) que coinciden con tu perfil.
• Un resumen diario en la app y una notificación cuando hay novedades.

Cómo funciona
1. Creas tu cuenta con tu Gmail, sin escribir tus datos (o con otro correo: te llega un código), y la pruebas 15 días gratis.
2. Eliges tus palabras clave, regiones y tipos de oferta.
3. Cada mañana revisas en un solo lugar lo que salió para ti y abres la publicación original para postular o cotizar.

Pensado para proveedores, pequeñas empresas, profesionales y personas que buscan trabajo en el sector público.

NEOESTADO no realiza trámites ante el Estado, no presenta cotizaciones ni postulaciones por ti y no garantiza resultados en ningún proceso.

Privacidad: https://neoestado.com/privacidad
Términos: https://neoestado.com/terminos
```

## Notas para la revisión (Play Console → «Notas para el revisor» al enviar)

```
NEOESTADO is a private, independent app. It is not affiliated with or authorized by any government entity.
It only aggregates public information. Official sources, linked in the description and inside the app
(login screen → "¿Qué es NEOESTADO? / Fuentes oficiales", and below the results), are:
1. SEACE business opportunities (OECE): https://www.gob.pe/703-acceder-a-oportunidades-de-negocio-con-el-estado
2. SEACE minor contracts (OECE): https://www.gob.pe/7505-consultar-los-buscadores-publicos-del-sistema-electronico-de-contrataciones-del-estado-seace
3. Empleos Perú (MTPE, Ministry of Labour): https://www.gob.pe/23475-buscar-trabajo-en-el-portal-empleos-peru
4. Talento Perú (SERVIR): https://www.gob.pe/talentoperu
ABOUT THE LAST REJECTION ("Insufficient Sources Provided"): some accounts, including the review account, also received quotations
from one more public institution that was not listed in the description. We removed that source from the app for ALL accounts
(server-side change, no new build needed). The app now shows only the four sources above, and the description lists all of them.
ABOUT THE EARLIER REJECTION ("source link not working"): the previous links pointed directly to the government portals
(seace.gob.pe, empleosperu.gob.pe, servir.gob.pe). They work from Peru, but in our tests from other countries they
often returned HTTP 403 or timed out. We replaced them with the official page of each portal on gob.pe,
the Peruvian government's official website, which opened in our tests from Peru and from several other countries.
Every item in the feed names its source and opens the original notice on that entity's portal. If a notice does not load
during review, it is because that portal may block connections from outside Peru; please try from a Peruvian IP address.
To sign in with the review account: on the login screen tap "Usar otro correo", type the review email, tap "Recibir código" and enter the fixed 6-digit code.
```
