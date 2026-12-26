# NEOESTADO · App móvil (Flutter, Android e iOS)

Quien es nuevo **crea su cuenta en la app y la prueba 15 días gratis**; el suscriptor entra con el **correo con el que está
registrado en el panel** (con «Continuar con Google», que toma nombre y correo del celular; con «Usar otro correo» llega un código de 6 dígitos), elige qué quiere recibir (**cotizaciones y licitaciones**, **ofertas de empleo** o ambas)
y ve cada mañana lo que encontró el bot. Las **cotizaciones de la UNIQ** solo las ve quien las tiene activadas por el administrador en el panel.

- La prueba es una sola vez por correo (`PANEL_TRIAL_DAYS` en el panel). Cada quien puede eliminar su cuenta desde el menú.
- Si su pago no está vigente (o está en pausa) ve el aviso para renovar, no los resultados.
- Lo que cambia en la app se guarda en su ficha del panel: también cambia su correo y su Telegram.
- Android revisa cada ~2 horas en segundo plano y avisa con una notificación cuando hay novedades. iOS actualiza al abrir la app.

## Compilar (Windows)

Entorno ya instalado en `D:\dev` (Flutter, JDK 17, Android SDK):

```powershell
$env:JAVA_HOME = 'D:\dev\jdk17'; $env:Path = "D:\dev\flutter\bin;$env:JAVA_HOME\bin;$env:Path"
cd D:\Proyectos-GitHub\neoestado\app
flutter build apk --release --dart-define=API_URL=https://TU_DOMINIO_O_IP:8443 --dart-define=WHATSAPP=51999999999
```

El APK queda en `build\app\outputs\flutter-apk\app-release.apk`.

| Opción `--dart-define` | Para qué |
|---|---|
| `API_URL` | Dirección del panel (por defecto `http://10.0.2.2:8000`, el panel local visto desde el emulador) |
| `GOOGLE_SERVER_CLIENT_ID` | ID de cliente OAuth tipo **Aplicación web**. Sin él no aparece el botón de Google |
| `GOOGLE_IOS_CLIENT_ID` | ID de cliente OAuth tipo **iOS** (solo iPhone) |
| `WHATSAPP` | Número para el botón «Renovar por WhatsApp» (con 51, sin +) |

**Certificados:** `assets/ca.pem` lleva las raíces públicas de Let's Encrypt (ISRG X1 y X2) y de Google (GTS R1 y R4), que firman
`neoestado.com` y Android 7.0 no trae: no las quites o la app deja de conectar ahí. Si el panel va en `https://IP:8443`, con el
certificado propio de Caddy, **agrega** su CA raíz al archivo antes de compilar:

```bash
docker exec neoestado-web cat /data/caddy/pki/authorities/local/root.crt
```

Con un dominio y certificado público no hace falta agregar nada.

## Ingreso con Google (el principal; si se compila sin su ID solo queda el código por correo)

1. En Google Cloud Console → *APIs y servicios → Credenciales* crea tres IDs de cliente OAuth:
   **Aplicación web**, **Android** (paquete `pe.neoestado.app` + huella SHA-1 de tu clave de firma) e **iOS**
   (bundle `pe.neoestado.neoestado`).
2. En el panel: `GOOGLE_CLIENT_IDS=<web>,<ios>` (el `aud` que firma Google es el ID web en Android y el de iOS en iPhone).
3. Compila con `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web>` (y `GOOGLE_IOS_CLIENT_ID=<ios>`).
4. iOS: agrega en `ios/Runner/Info.plist` `GIDClientID` y el esquema de URL invertido del cliente iOS.

Huella SHA-1 de la clave de firma: `keytool -list -v -keystore TU_CLAVE.jks`.

Google Play vuelve a firmar la app con claves propias: cada una necesita su cliente **Android** o «Continuar con Google» falla en la
app instalada desde Play. Registradas el 24/12/2026 las 3 de *Play Console → Protegida con Play → Firma de aplicaciones*; si se
cambia la clave ahí, agrega la nueva huella.

## Firma para publicar

Crea `android/key.properties` (no se sube a git):

```
storePassword=...
keyPassword=...
keyAlias=neoestado
storeFile=D:/dev/neoestado-release.jks
```

Sin ese archivo el APK se firma con la clave de depuración (sirve para instalar y probar, no para Play Store).

## Aviso de versión nueva

Al abrir la app se pregunta a Google Play si hay una versión nueva (`lib/updater.dart`) y se descarga sin salir de la
app. Solo funciona en Android **instalada desde Google Play**; con el APK de la web o sin internet no aparece nada.

- **Normal:** franja al pie con «Actualizar» y «Más tarde» (no insiste con esa versión durante 3 días).
- **Crítica:** además, un cuadro cada vez que se abre la app y una franja que no se quita. Nunca bloquea.

Una versión es crítica si se publica con `inAppUpdatePriority` 4 o 5. Google solo deja fijarlo con la
[Play Developer API](https://developer.android.com/guide/playcore/in-app-updates#check-priority) (`edits.tracks`) al
publicar esa versión, y no se puede cambiar después. Lo que se publica a mano en Play Console sale como normal.

**Probarlo:** Play Console → *Uso interno compartido de apps*. Instala la versión actual con su enlace, sube otra con
un número de compilación mayor (`+N` en `pubspec.yaml`), abre su enlace **sin instalarla** y luego abre la app. La
prioridad no se puede probar así.

## iOS (iPhone)

El proyecto ya está preparado: identificador `pe.neoestado.app` (el mismo de Android), avisos push
(`Runner.entitlements` y `UIBackgroundModes`), esquema de URL para «Continuar con Google» y `Podfile` con iOS 15.

**Sin Mac:** cada cambio en `app/` se compila en una Mac de GitHub (`.github/workflows/app-ios.yml`, pestaña
*Actions*). Así se sabe si algo se rompe en iPhone.

**Para publicarla falta (una sola vez):**
1. Cuenta de Apple Developer (USD 99 al año) y registrar el identificador `pe.neoestado.app` con *Push Notifications*.
2. Firebase → agregar app iOS `pe.neoestado.app` → descargar `GoogleService-Info.plist` a `ios/Runner/`.
3. Apple Developer → *Keys* → crear una clave APNs (.p8) y subirla en Firebase → *Cloud Messaging* → app iOS.
4. Google Cloud → crear el cliente OAuth tipo **iOS** (`pe.neoestado.app`); poner su ID invertido en
   `GOOGLE_REVERSED_CLIENT_ID` (`ios/Flutter/Debug.xcconfig` y `Release.xcconfig`), agregar su ID a `GOOGLE_CLIENT_IDS`
   del panel y compilar con `--dart-define=GOOGLE_IOS_CLIENT_ID=<id ios>`.
5. Compilar y subir a TestFlight: en una Mac (`flutter build ipa ...`) o con un servicio en la nube (Codemagic).

## Panel (backend)

La app usa `/api/app/*` del panel (`panel/routes/api.php`): `login/code`, `login/verify`, `login/google`, `register/code`, `me`,
`preferences`, `feed`, `regions`, `logout`. El bot publica lo encontrado con `POST /api/bot/feed`.
El panel necesita correo SMTP (`MAIL_*`, lo pide `deploy/vps/preparar.sh`) para enviar los códigos.

## Publicar el APK para los suscriptores

El panel sirve la app en `https://neoestado.com/app` y, en cuanto el APK está subido, cada informe por correo
trae el botón «Descargar la app NEOESTADO (Android)».

```bash
flutter build apk --release --dart-define=API_URL=https://neoestado.com --dart-define=GOOGLE_SERVER_CLIENT_ID=<ID web de Google>
scp build/app/outputs/flutter-apk/app-release.apk root@VPS:/root/NEOESTADO.apk
# en el VPS:
docker cp /root/NEOESTADO.apk neoestado-panel:/data/NEOESTADO.apk
```

Firma: `android/key.properties` y `android/neoestado-release.jks` (no van a git). **Guarda una copia**:
sin esa clave los celulares no aceptan actualizaciones encima de la app instalada.
