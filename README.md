# AutoTrack

AutoTrack permite supervisar el traslado de vehículos nuevos desde Android o Chrome. El conductor comparte su posición y el supervisor sigue el vehículo en el mapa. Ambos pueden conversar sin iniciar sesión.

## Funcionalidades principales

- Seguimiento en primer plano al entrar y cada 15 segundos. El chat mantiene activo el seguimiento y salir del rol lo detiene.
- El supervisor ve «Sin ubicación actual» si la última posición tiene 45 segundos o más. El marcador gris conserva la última ubicación conocida y vuelve a azul al recibir una posición reciente.
- Detección de frenazos desde −5 m/s². Dos eventos distintos en menos de 60 segundos generan una alerta y un mensaje del sistema.
- Ruta por carretera, distancia restante y duración estimada. El marcador se actualiza en vivo. Pulsa **Actualizar ruta** para recalcular desde la posición más reciente.
- Chat en tiempo real con historial, hora y remitente.

## Roles

| Rol | Acciones |
| --- | --- |
| Conductor | Autorizar la ubicación, revisar el guardado, elegir acelerómetro real o simulado y conversar con el supervisor. |
| Supervisor | Consultar el mapa, actualizar la ruta, revisar las últimas alertas y conversar con el conductor. |

Para usar el sensor real, fija el teléfono verticalmente con la pantalla hacia el conductor. En Chrome se inicia el simulador. Para probar una alerta, pulsa **Simular frenazo**, espera a que termine la secuencia y repite antes de un minuto.

## Tecnologías

Flutter y Dart con Material 3, Supabase PostgreSQL y Realtime, Geolocator, Sensors Plus, Flutter Map, OpenStreetMap y OSRM. El [servidor de demostración de OSRM](https://project-osrm.org/docs/v5.24.0/api/) recibe el origen y el destino al calcular la ruta. La duración estimada no incluye tráfico en vivo.

## Arquitectura y estructura

Las pantallas muestran el estado de los controladores. Los servicios acceden a los sensores, la base de datos y la API de rutas.

```text
lib/
  main.dart       Inicio de Flutter y Supabase
  core/           Configuración, destino y tema
  models/         Roles, ubicaciones, frenazos, mensajes y rutas
  services/       Sensores, detección, persistencia y consultas HTTP
  controllers/    Estado, temporizadores y suscripciones
  screens/        Selección de rol, conductor, supervisor y chat
  widgets/        Mapa, indicadores y componentes compartidos
supabase/         Esquema SQL y políticas de acceso
test/             Pruebas automatizadas
docs/capturas/    Evidencias visuales
```

## Configuración de Supabase

1. Crea un proyecto de demostración en [Supabase](https://supabase.com/dashboard).
2. En **SQL Editor**, abre una consulta, pega [supabase/schema.sql](supabase/schema.sql) y pulsa **Run**.
3. Comprueba que `ubicaciones`, `frenazos` y `mensajes` estén en la publicación `supabase_realtime`.
4. Copia la URL HTTPS de **Connect** y la clave pública de **Settings → API Keys** con prefijo `sb_publishable_`.

**Privacidad.** Las políticas de este prototipo permiten al rol anónimo leer e insertar datos. Usa datos de prueba. La clave pública se puede extraer del APK. Nunca incluyas claves administrativas en la aplicación ni en Git.

## Ejecución

Instala Flutter con Dart 3.13.3 o superior compatible y configura Chrome o el SDK de Android. Desde la raíz del proyecto, ejecuta en PowerShell lo siguiente.

```powershell
flutter pub get
$url = (Read-Host "URL de Supabase").Trim().TrimEnd('/')
$key = (Read-Host "Clave pública de Supabase").Trim()
flutter run -d chrome "--dart-define=SUPABASE_URL=$url" "--dart-define=SUPABASE_PUBLISHABLE_KEY=$key"
```

Para Android, sustituye `chrome` por el identificador de `flutter devices`. Para probar ambos roles, abre dos instancias visibles con el mismo proyecto. En Chrome, la ubicación requiere localhost o HTTPS. Sin configuración, el modo local no sincroniza datos.

## Generación del APK

En la misma sesión de PowerShell, con el SDK de Android instalado y las dos variables definidas, ejecuta el comando de compilación.

```powershell
flutter build apk --release "--dart-define=SUPABASE_URL=$url" "--dart-define=SUPABASE_PUBLISHABLE_KEY=$key"
```

El archivo se genera en `build/app/outputs/flutter-apk/app-release.apk`. La configuración actual usa la firma de depuración para la entrega académica. Para publicar en una tienda se necesita una firma de distribución.

## Capturas de la aplicación

[Ver los 12 escenarios de aceptación](verificacion.md)

### Selección de rol

<img src="docs/capturas/1-Elegir_rol.png" alt="Selección de conductor o supervisor" width="300">

### Conductor

<img src="docs/capturas/2-rol_conductor.png" alt="Ubicación guardada y dos frenazos simulados" width="650">

### Supervisor

<img src="docs/capturas/3-rol-supervisor.png" alt="Ruta, distancia, tiempo estimado y alertas del supervisor" width="480">

### Chat entre conductor y supervisor

![Conversación en las dos instancias y alertas del sistema](docs/capturas/4.chat-supervisor-conductor.png)
