# AutoTrack

Aplicación móvil para supervisar el traslado de vehículos nuevos. Tendrá dos roles predefinidos, conductor y supervisor, sin inicio de sesión.

## Estado actual

La fase 3 prepara los servicios de Supabase. Las pantallas siguen usando datos de ejemplo, incluso al proporcionar las variables. El simulador funciona localmente y el chat descarta los mensajes al cerrar la pantalla. Sin configuración, la aplicación abre en modo demostración.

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

**Usa un proyecto de demostración y datos ficticios.** Las políticas RLS permiten que cualquier persona con acceso a la clave pública lea e inserte ubicaciones, frenazos y mensajes, incluso como remitente del sistema. No se verifica la identidad ni se conceden permisos de actualización o eliminación a `anon`. Estas políticas no son adecuadas para producción.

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
