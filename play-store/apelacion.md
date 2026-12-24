# Apelación ante Google Play (por si rechazan la 1.4.1)

Usar solo si Google vuelve a rechazar NEOESTADO (`pe.neoestado.app`) por «Misleading Claims / Insufficient Sources Provided». Se envía desde el correo del rechazo → *Submit an appeal*, o en Play Console →
*Estado según las políticas* → el problema → *Apelar*. Google responde en hasta 7 días.

Antes de apelar, revisa que todo lo que dice la apelación siga siendo cierto: abre cada enlace y mira la app 1.4.1.
Desde la versión siguiente la lista de fuentes ya no está en el ingreso: se abre con «¿Qué es NEOESTADO? / Fuentes oficiales».

## Texto (en inglés, el idioma que revisa Google)

```
App: NEOESTADO (pe.neoestado.app) – version 1.4.1 (version code 8), closed testing track "Alpha".

We believe this version complies with the Misleading Claims policy for apps that provide government information.
NEOESTADO is a private, independent app. It is not a government entity, does not represent any public body, and is
not affiliated with or authorized by OECE, MTPE, SERVIR or UNIQ. It does not facilitate government services: it only
shows public procurement notices and public job offers, and links users to the official portal.

1. Official sources in the store description (first lines of the full description, es-419). This is the complete
   list; the app uses no other source:
   1) SEACE business opportunities (OECE): https://prod4.seace.gob.pe/openegocio/
   2) SEACE minor contracts (OECE): https://prod6.seace.gob.pe/buscador-publico/contrataciones
   3) Online quotations of UNIQ, a public university: https://cotizaciones.uniq.edu.pe/cotizaciones/ver_cotizaciones
   4) Empleos Perú (Ministry of Labour, MTPE): https://mtpe-candidatos.empleosperu.gob.pe/search-jobs
   5) Talento Perú (SERVIR): https://app.servir.gob.pe/DifusionOfertasExterno/faces/consultas/ofertas_laborales.xhtml

2. Disclaimer: the description starts with "AVISO: NEOESTADO es una app privada e independiente. NO es una entidad
   del Estado, NO representa a ningún organismo público y no está afiliada ni autorizada por el OECE, el MTPE,
   SERVIR ni la UNIQ." (Notice: NEOESTADO is a private, independent app. It is NOT a government entity, does NOT represent any
   public body and is not affiliated with or authorized by OECE, MTPE, SERVIR or UNIQ.)

3. Inside the app (version 1.4.1):
   - The login screen shows the same disclaimer and a tappable "Fuentes oficiales" (official sources) list with the
     URLs above.
   - The same disclaimer and list appear below the results.
   - "Acerca de NEOESTADO" (About) has a "No somos el Estado" (we are not the government) section and the same
     tappable official sources.
   - Every notice in the feed names its source and opens the official portal when tapped.

4. Public pages: https://neoestado.com/app (also lists the official sources), privacy policy
   https://neoestado.com/privacidad and terms https://neoestado.com/terminos.

Please review the updated listing and version 1.4.1. If any further change is required, please tell us exactly
which element is still missing and we will fix it right away.
Contact: soporte@neoestado.com
```

## Si piden algo más

- **Cuenta de prueba:** la app solo deja entrar a suscriptores. La cuenta de revisión para Google está en el panel
  (commit `705d823`, «Cuenta de revisión para Google Play»); revisa que siga activa en *Contenido de la app → Acceso
  a la app*.
- **Capturas:** si dicen que las capturas parecen oficiales, rehacerlas en `play-store/capturas/` con el aviso visible.
- **Nombre:** se dejó «NEOESTADO», sin «SEACE» ni «Estado» en el título, a propósito.
