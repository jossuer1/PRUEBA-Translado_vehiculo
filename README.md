# AutoTrack

Aplicación móvil para supervisar el traslado de vehículos nuevos. Tendrá dos roles predefinidos, conductor y supervisor, sin inicio de sesión.

## Estado actual

La fase 7 incorpora historial y chat en vivo entre conductor y supervisor. El seguimiento en primer plano continúa mientras el conductor abre el chat.

## Probar el chat

Abre dos instancias con el mismo proyecto Supabase, una por rol. Entra al chat desde ambas y envía un mensaje en cada dirección. El texto se limpia cuando Supabase confirma la inserción. Ante un fallo de conexión, revisa el historial antes de reenviar un mensaje sin confirmar.

Los mensajes se ordenan por fecha e identificador. Al conectar o reconectar se recupera el historial y se combina con las inserciones de Realtime. El supervisor conserva su suscripción a los frenazos mientras el chat está abierto. Cada evento peligroso guardado genera un mensaje de sistema desde el conductor. El chat es compartido y público, sin autenticación ni conversaciones privadas. Evita enviar información sensible.

## Rutas por carretera

El supervisor envía la primera posición válida y el destino de `TrackingConfig.destination` al [servidor público de demostración de OSRM](https://project-osrm.org/docs/v5.24.0/api/). La petición a `https://router.project-osrm.org/route/v1/driving/` usa longitud,latitud para cada punto y los parámetros `overview=full` y `geometries=geojson`. Utiliza solo coordenadas que puedas compartir con este servicio externo.

El marcador se mueve con Realtime. La línea, la distancia y la duración corresponden a la última consulta. Pulsa **Actualizar ruta** para recalcular desde la posición más reciente. La duración se redondea al siguiente minuto y no incluye datos de tráfico en vivo.

El servicio de demostración puede no estar disponible. Si tarda más de 12 segundos, falla o no encuentra una ruta, el mapa permanece visible y puedes pulsar **Reintentar**. La aplicación no estima la distancia en línea recta.

## Probar el seguimiento

**Privacidad.** Las políticas de demostración permiten leer las posiciones y frenazos con la clave pública. Usa un entorno controlado y evita compartir recorridos privados. Sin configurar Supabase, las lecturas del conductor solo se muestran localmente.

1. Ejecuta la aplicación con las variables indicadas más abajo. En Chrome usa localhost o HTTPS. Abre el supervisor y el conductor en dispositivos distintos o en dos ventanas visibles. Una pestaña oculta puede suspender el seguimiento.
2. Al entrar como conductor, autoriza la ubicación. Comprueba la hora, las coordenadas y el estado de guardado. Si el permiso está bloqueado, habilítalo en los ajustes del sistema o del sitio y pulsa **Reintentar**.
3. Comprueba la primera inserción en `ubicaciones` y las siguientes cada 15 segundos. Se omite un intervalo si sigue pendiente la solicitud anterior. El chat mantiene la sesión. Ocultar la aplicación pausa el seguimiento y salir detiene los envíos.
4. En el supervisor, el destino rojo está en −0.2105, −78.1910. El marcador azul aparece cuando hay una posición. El botón de encuadre permite volver a ver ambos después de mover el mapa. La hora indica la antigüedad de la última posición, no la presencia del conductor.

## Probar los frenazos

En el móvil se inicia el sensor real. Fija el teléfono vertical, con la pantalla hacia el conductor y la parte trasera hacia el parabrisas. El eje longitudinal es −Z, de modo que el frenado tiene signo negativo. Otra orientación requiere ajustar el eje o signo. Se usa la aceleración sin gravedad y se ignoran magnitudes inferiores a 0,1 m/s².

En Chrome se inicia el simulador. Si el navegador no entrega lecturas reales durante tres segundos, se indica que el sensor no está disponible. El deslizador vuelve a cero al soltarlo. El botón reproduce 0 → −2 → −6 → −8 → −4 → 0 m/s².

Abre el supervisor en otra pestaña antes de simular dos frenazos. Espera a que termine la primera secuencia y repite antes de 60 segundos. Con Supabase configurado, el supervisor recibe la segunda alerta por Realtime. El mensaje automático se guarda en la tabla mensajes. Cada frenazo conserva la última posición válida disponible o coordenadas nulas si todavía no hay una lectura.

El detector compara los inicios dentro de la sesión del conductor. Se activa a −5 m/s² o menos, conserva el pico más negativo y finaliza al alcanzar −1 m/s² o más, cambiar de fuente o salir. Exige dos segundos entre inicios. A los 60 segundos exactos comienza un evento independiente. Los parámetros están en `lib/services/braking_detector.dart`. Abrir el chat mantiene el seguimiento activo y salir del rol lo detiene.

## Tecnologías previstas

- Flutter y Dart para la aplicación móvil.
- Supabase para almacenar y sincronizar datos.
- GPS y acelerómetro para registrar la ubicación y el movimiento del vehículo.
- Flutter Map y una API de rutas para visualizar los recorridos.

## Ejecución

Con Flutter instalado y un dispositivo o emulador disponible, ejecuta desde la raíz del proyecto:

```sh
flutter pub get
flutter run
```

## Configurar Supabase para el prototipo

**Usa un proyecto de demostración y datos de prueba no sensibles.** Las políticas RLS permiten que cualquier persona con acceso a la clave pública lea e inserte ubicaciones, frenazos y mensajes, incluso como remitente del sistema. No se verifica la identidad ni se conceden permisos de actualización o eliminación a `anon`. Estas políticas no son adecuadas para producción.

1. Abre un proyecto nuevo en el [panel de Supabase](https://supabase.com/dashboard). En **SQL Editor**, selecciona **New query**.
2. Copia todo el contenido de [supabase/schema.sql](supabase/schema.sql), pégalo y pulsa **Run**. El script presupone la publicación estándar `supabase_realtime`. No migra tablas preexistentes con columnas diferentes.
3. En **Table Editor**, confirma que existen `ubicaciones`, `frenazos` y `mensajes`. Comprueba la publicación en el editor SQL con esta consulta. Debe devolver tres filas.

```sql
select tablename from pg_publication_tables
where pubname = 'supabase_realtime' and schemaname = 'public'
  and tablename in ('ubicaciones', 'frenazos', 'mensajes');
```

4. Obtén **Project URL** desde **Connect** y la clave **Publishable** desde **Settings → API Keys**. Se requiere una URL HTTPS y una clave con prefijo `sb_publishable_`. Los valores de `--dart-define` son visibles en la aplicación compilada. Nunca uses claves secretas o administrativas.
5. En PowerShell, ejecuta lo siguiente desde la raíz. Introduce los valores de tu proyecto cuando se soliciten.

```powershell
flutter pub get
$url = Read-Host "URL del proyecto"
$key = Read-Host "Clave pública de Supabase"
flutter run -d chrome --dart-define="SUPABASE_URL=$url" --dart-define="SUPABASE_PUBLISHABLE_KEY=$key"
```

Para Android, consulta `flutter devices` y sustituye `chrome` por el identificador del dispositivo. Vuelve a ejecutar el comando si cambias las variables. Inicializar el cliente no comprueba la conexión ni los permisos.

Los servicios de `lib/services/` devuelven `false` si falla una inserción y `null` si falla una consulta. La última ubicación también devuelve `null` cuando no hay registros. Los historiales vacíos devuelven listas vacías. Las suscripciones reciben solo inserciones nuevas y se deben cancelar al dejar de usarlas. Sin cliente, terminan sin emitir datos.
