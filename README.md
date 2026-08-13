# Ocupa2

Aplicación móvil desarrollada en Flutter para publicar, explorar y gestionar trabajos temporales consumiendo la API oficial de Ocupa2.

## Funcionalidades principales

- Registro, inicio de sesión, recuperación y cambio de contraseña.
- Perfil de usuario y persistencia segura del JWT.
- Noticias y videos de empleo.
- Exploración de ofertas, filtros, mapa, likes y aplicaciones.
- Publicación de ofertas con imagen, ubicación y pago simulado.
- Gestión de candidatos y selección de ganador.
- Contratos: términos, aceptación/rechazo, comentarios, fotos y cancelación.
- Experiencias y certificados.
- Historial de pagos.
- Foro comunitario.
- Pantalla Acerca de con datos del desarrollador y accesos a teléfono/Telegram.

## Ejecutar el proyecto

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## APK release

```bash
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`.
