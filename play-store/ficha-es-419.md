# Ficha de Google Play (es-419)

Corrige el rechazo del 25/12/2026 («El enlace de la fuente no funciona o no se puede acceder a él»). Los portales del SEACE,
Empleos Perú y Talento Perú responden desde el Perú, pero dan error 403 o no contestan desde muchos otros países, y lo más
probable es que el revisor los abriera desde fuera. Por eso la ficha enlaza la página de **gob.pe** que presenta cada portal y
nombra los portales sin su dirección. No vuelvas a poner aquí direcciones de `seace.gob.pe`, `empleosperu.gob.pe` ni `servir.gob.pe`.

La ficha lista las fuentes que ven todas las cuentas; las que el administrador habilita cuenta por cuenta se citan
dentro de la app a quien las tiene, y la nota para el revisor lo avisa. Si el bot suma un portal, agrégalo aquí, en `app/lib/widgets.dart` y en la web antes de publicar.
Pegar en Play Console → *Presencia en la tienda → Ficha principal*. Va con la 1.5.1 (10).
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
La información del Estado que muestra la app sale de portales oficiales como estos. Cada enlace abre la página del portal en gob.pe, la plataforma oficial del Estado peruano:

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
ABOUT THE PREVIOUS REJECTION ("source link not working"): the previous links pointed directly to the government portals
(seace.gob.pe, empleosperu.gob.pe, servir.gob.pe). They work from Peru, but in our tests from other countries they
often returned HTTP 403 or timed out. We replaced them with the official page of each portal on gob.pe,
the Peruvian government's official website, which opened in our tests from Peru and from several other countries.
A few accounts that the administrator enables one by one also receive quotations from one more public institution; those
users see that source named and linked in the same list inside the app.
Every item in the feed names its source and opens the original notice on that entity's portal. If a notice does not load
during review, it is because that portal may block connections from outside Peru; please try from a Peruvian IP address.
To sign in with the review account: on the login screen tap "Usar otro correo", type the review email, tap "Recibir código" and enter the fixed 6-digit code.
```
