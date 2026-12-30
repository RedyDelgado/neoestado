# Apelación ante Google Play (por si rechazan la ficha con las cuatro fuentes)

Primero se publica el panel sin la quinta fuente en la app y se envía la ficha corregida; esto es solo por si Google vuelve a rechazar NEOESTADO (`pe.neoestado.app`) por «Misleading
Claims» (fuentes insuficientes o enlaces que no abren). Se envía desde el correo del rechazo → *Submit an appeal*, o en Play Console →
*Estado según las políticas* → el problema → *Apelar*. Google responde en hasta 7 días.

Antes de apelar, revisa que todo lo que dice siga siendo cierto: abre cada enlace desde el Perú y desde fuera, y mira la app 1.5.1,
la ficha publicada y `https://neoestado.com/app`.

## Texto (en inglés, el idioma que revisa Google)

```
App: NEOESTADO (pe.neoestado.app) – version 1.5.1 (version code 10), closed testing track "Alpha".

We believe this version complies with the Misleading Claims policy for apps that provide government information.
NEOESTADO is a private, independent app. It is not a government entity, does not represent any public body, and is
not affiliated with or authorized by OECE, MTPE or SERVIR. It does not facilitate government services: it only
shows public procurement notices and public job offers, and links users to the official portal.

1. Official sources in the store description (first lines of the full description, es-419). Each link is the page of the
   portal on gob.pe, the Peruvian government's official website:
   1) SEACE business opportunities (OECE): https://www.gob.pe/703-acceder-a-oportunidades-de-negocio-con-el-estado
   2) SEACE minor contracts (OECE): https://www.gob.pe/7505-consultar-los-buscadores-publicos-del-sistema-electronico-de-contrataciones-del-estado-seace
   3) Empleos Perú (Ministry of Labour, MTPE): https://www.gob.pe/23475-buscar-trabajo-en-el-portal-empleos-peru
   4) Talento Perú (SERVIR): https://www.gob.pe/talentoperu
   These are all the sources shown in the app. When version 1.5.1 was rejected ("Insufficient Sources Provided"), some accounts,
   including the review account, also saw one more public institution that was not listed; it was removed for all accounts.

2. Why the earlier links did not open: version 1.5.0 was rejected because a source link was not accessible. Those links
   pointed directly to the government portals (seace.gob.pe, empleosperu.gob.pe and servir.gob.pe). They work from Peru,
   but in our tests on December 25, 2026 from other countries they often returned HTTP 403 or timed out. We do not
   control those portals, so we replaced the links with the gob.pe pages above, which returned HTTP 200 in our
   tests from Peru and from several other countries. Individual notices still open the original publication on the
   entity's portal, so they may need a Peruvian IP address; the description and the app say so.

3. Disclaimer: the description starts with "AVISO: NEOESTADO es una app privada e independiente. NO es una entidad
   del Estado, NO representa a ningún organismo público y no está afiliada ni autorizada por el OECE, el MTPE ni
   SERVIR." (Notice: NEOESTADO is a private, independent app. It is NOT a government entity, does NOT represent any
   public body and is not affiliated with or authorized by OECE, MTPE or SERVIR.)

4. Inside the app (version 1.5.1):
   - The login screen links to "¿Qué es NEOESTADO? / Fuentes oficiales" (official sources), which has a "No somos el
     Estado" (we are not the government) section and the tappable list of URLs above.
   - The same disclaimer and list appear below the results.
   - Every notice in the feed names its source and opens the original publication when tapped.

5. Public pages: https://neoestado.com/app (also lists the official sources), privacy policy
   https://neoestado.com/privacidad and terms https://neoestado.com/terminos.

Please review the updated listing and version 1.5.1. If any further change is required, please tell us exactly
which element is still missing and we will fix it right away.
Contact: soporte@neoestado.com
```

## Si piden algo más

- **Cuenta de prueba:** la app solo deja entrar a suscriptores. La cuenta de revisión para Google está en el panel
  (commit `705d823`, «Cuenta de revisión para Google Play»); revisa que siga activa en *Contenido de la app → Acceso
  a la app*.
- **Capturas:** si dicen que las capturas parecen oficiales, rehacerlas en `play-store/capturas/` con el aviso visible.
- **Nombre:** se dejó «NEOESTADO», sin «SEACE» ni «Estado» en el título, a propósito.
