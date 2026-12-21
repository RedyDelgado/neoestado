# Apelación ante Google Play (por si rechazan la 1.3.2)

Usar solo si Google vuelve a rechazar NEOESTADO (`pe.neoestado.app`) por «Misleading Claims / Missing Source Link
for Government Information». Se envía desde el correo del rechazo → *Submit an appeal*, o en Play Console →
*Estado según las políticas* → el problema → *Apelar*. Google responde en hasta 7 días.

Antes de apelar, revisa que todo lo que dice la apelación siga siendo cierto: abre cada enlace y mira la app 1.3.2.

## Texto (en inglés, el idioma que revisa Google)

```
App: NEOESTADO (pe.neoestado.app) – version 1.3.2 (version code 6), closed testing track "Alpha".

We believe this version complies with the Misleading Claims policy for apps that provide government information.
NEOESTADO is a private, independent app. It is not a government entity, does not represent any public body, and is
not affiliated with or authorized by OECE, MTPE or SERVIR. It does not facilitate government services: it only
shows public procurement notices and public job offers, and links users to the original publication.

1. Official sources in the store description (first lines of the full description, es-419):
   - SEACE / OECE (public procurement):
     https://prod4.seace.gob.pe/openegocio/
     https://prod6.seace.gob.pe/buscador-publico/contrataciones
     https://www.gob.pe/oece
   - Empleos Perú / Ministry of Labour (MTPE):
     https://www.empleosperu.gob.pe/
     https://www.gob.pe/mtpe
   - Talento Perú / SERVIR (civil service):
     https://app.servir.gob.pe/DifusionOfertasExterno/faces/consultas/ofertas_laborales.xhtml
     https://www.gob.pe/servir

2. Disclaimer: the description starts with "AVISO: NEOESTADO es una app privada e independiente. NO es una entidad
   del Estado, NO representa a ningún organismo público y no está afiliada ni autorizada por el OECE, el MTPE ni
   SERVIR." (Notice: NEOESTADO is a private, independent app. It is NOT a government entity, does NOT represent any
   public body and is not affiliated with or authorized by OECE, MTPE or SERVIR.)

3. Inside the app (version 1.3.2):
   - The login screen shows the same disclaimer and a tappable "Fuentes oficiales" (official sources) list with the
     URLs above.
   - "¿Qué es NEOESTADO?" (About) has a "No somos el Estado" (we are not the government) section and the same
     tappable official sources.
   - Every notice in the feed has a button that opens its original publication on the official portal.

4. Public pages: https://neoestado.com/app (also lists the official sources), privacy policy
   https://neoestado.com/privacidad and terms https://neoestado.com/terminos.

Please review the updated listing and version 1.3.2. If any further change is required, please tell us exactly
which element is still missing and we will fix it right away.
Contact: soporte@neoestado.com
```

## Si piden algo más

- **Cuenta de prueba:** la app solo deja entrar a suscriptores. La cuenta de revisión para Google está en el panel
  (commit `705d823`, «Cuenta de revisión para Google Play»); revisa que siga activa en *Contenido de la app → Acceso
  a la app*.
- **Capturas:** si dicen que las capturas parecen oficiales, rehacerlas en `play-store/capturas/` con el aviso visible.
- **Nombre:** se dejó «NEOESTADO», sin «SEACE» ni «Estado» en el título, a propósito.
