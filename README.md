# AutoTrack

Aplicación móvil para supervisar el traslado de vehículos nuevos. Tendrá dos roles predefinidos, conductor y supervisor, sin inicio de sesión.

## Estado actual

La fase 2 permite elegir rol, consultar los paneles y abrir el chat en Android, iOS y Chrome. Los datos son de ejemplo. El simulador funciona localmente y el chat descarta los mensajes al cerrar la pantalla. Para probar en Chrome, ejecuta `flutter run -d chrome`.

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
