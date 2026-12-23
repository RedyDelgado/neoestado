# Ficha de Google Play (es-419)

Corrige el rechazo del 22/12/2026 («Insufficient Sources Provided»): faltaba citar el portal de cotizaciones de la UNIQ,
que la app muestra a quien lo activa, y el buscador de Empleos Perú que abren los avisos. Ahora están **todas** las fuentes,
numeradas. Si el bot suma un portal, agrégalo aquí, en `app/lib/widgets.dart` y en la web antes de publicar.
Pegar en Play Console → *Presencia en la tienda → Ficha principal*. Enlaces comprobados el 23/12/2026. Va con la 1.4.1 (8).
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
AVISO: NEOESTADO es una app privada e independiente. NO es una entidad del Estado, NO representa a ningún organismo público y no está afiliada ni autorizada por el OECE, el MTPE, SERVIR ni la UNIQ. Solo reúne información que esas entidades publican en sus portales oficiales.

FUENTES OFICIALES DE LA INFORMACIÓN
Toda la información del Estado que muestra la app sale de estos 5 portales oficiales, y de ningún otro:

1. SEACE, Oportunidades de negocio (licitaciones, concursos y subastas). Entidad: Organismo Especializado para las Contrataciones Públicas Eficientes, OECE.
https://prod4.seace.gob.pe/openegocio/

2. SEACE, Contrataciones menores (cotizaciones de hasta 8 UIT). Entidad: OECE.
https://prod6.seace.gob.pe/buscador-publico/contrataciones

3. Cotizaciones en línea de la UNIQ. Entidad: Universidad Nacional Intercultural de Quillabamba, universidad pública.
https://cotizaciones.uniq.edu.pe/cotizaciones/ver_cotizaciones

4. Empleos Perú (ofertas de empleo). Entidad: Ministerio de Trabajo y Promoción del Empleo, MTPE.
https://mtpe-candidatos.empleosperu.gob.pe/search-jobs

5. Talento Perú (ofertas de empleo público). Entidad: Autoridad Nacional del Servicio Civil, SERVIR.
https://app.servir.gob.pe/DifusionOfertasExterno/faces/consultas/ofertas_laborales.xhtml

Páginas institucionales de esas entidades:
https://www.gob.pe/oece
https://www.gob.pe/uniq
https://www.gob.pe/mtpe
https://www.gob.pe/servir

Cada aviso indica su fuente y enlaza a ese portal oficial. Confirma siempre los datos, bases y plazos en la fuente oficial antes de postular o presentar una cotización.

QUÉ HACE NEOESTADO
NEOESTADO te avisa cada mañana de las oportunidades publicadas en los 5 portales indicados arriba que coinciden con lo que buscas.

Qué recibes
• Cotizaciones y contrataciones menores publicadas en el SEACE, filtradas por tus palabras clave y tus regiones.
• Cotizaciones en línea de la UNIQ, si las activas.
• Ofertas de empleo de Empleos Perú (MTPE) y Talento Perú (SERVIR) que coinciden con tu perfil.
• Un resumen diario en la app y una notificación cuando hay novedades.

Cómo funciona
1. Creas tu cuenta con tu correo (te llega un código) o con Google y la pruebas 7 días gratis.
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
(login screen, below the results, and "Acerca de NEOESTADO" → "Fuentes oficiales"), are:
1. SEACE business opportunities (OECE): https://prod4.seace.gob.pe/openegocio/
2. SEACE minor contracts (OECE): https://prod6.seace.gob.pe/buscador-publico/contrataciones
3. UNIQ, a public university, online quotations: https://cotizaciones.uniq.edu.pe/cotizaciones/ver_cotizaciones
4. Empleos Perú (MTPE, Ministry of Labour): https://mtpe-candidatos.empleosperu.gob.pe/search-jobs
5. Talento Perú (SERVIR): https://app.servir.gob.pe/DifusionOfertasExterno/faces/consultas/ofertas_laborales.xhtml
This is the complete list; the app uses no other source. Version 1.4.1 adds sources 3 and 4 and shows the list below the results too.
Every item in the feed names its source and links to that official portal.
```
