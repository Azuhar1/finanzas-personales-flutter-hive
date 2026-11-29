# Entorno de desarrollo

- Proyecto: **Mis finanzas** (finanzas_personales)
- Autor: Ryan Gómez
- Curso: COMP 2850 – Computación Móvil

## Computadora

- Sistema operativo: Windows 11 (versión 10.0.26300.9974)
- Editor: Visual Studio Code
- Terminal: PowerShell 7.7.0

## Versión de Flutter

Salida de `flutter --version`:

```
Flutter 3.47.5 • channel stable • https://github.com/flutter/flutter.git
Framework • revision 6a19cca564 (2 months ago) • 2026-09-17 14:13:22 -0400
Engine • hash ab598368592da0064197e2bc15c7f5b0a2c6bb1f (revision af7e796e16) (2 months ago) • 2026-09-16 18:35:09.000Z
Tools • Dart 3.13.4 • DevTools 2.60.0
```

## flutter doctor

```
[✓] Flutter (Channel stable, 3.47.5, on Microsoft Windows [Version 10.0.26300.9974], locale en-US)
[✓] Windows Version (Windows 11 or higher, 26H2, 2009)
[✓] Android toolchain - develop for Android devices (Android SDK version 36.0.0)
[✓] Chrome - develop for the web
[✓] Visual Studio - develop Windows apps (Visual Studio Community 2026 18.12.0)
[✓] Connected device (3 available)
[✓] Network resources

• No issues found!
```

## Dispositivo de prueba

- Dispositivo: PENDIENTE
- Versión de Android: PENDIENTE

La aplicación se probó en Android. La carpeta `ios/` se generó con
`flutter create --platforms=android,ios`, pero para compilar en iOS se necesita
macOS con Xcode.

## Dependencias

- hive: 2.2.3
- hive_flutter: 1.1.0

Se guardó `pubspec.lock` para conservar las versiones exactas.

## Captura

Aplicación ejecutándose en el emulador Pixel 10:

![Aplicación en el emulador](capturas/inicio.png)

## Pregunta de comprensión

**¿Qué necesita internet durante la preparación y qué podrá funcionar sin internet
después de instalar la aplicación?**

Internet se necesita para instalar Flutter y las herramientas de Android, para
descargar los paquetes con `flutter pub get` y para subir el proyecto a GitHub.
Después de instalar la aplicación, todo funciona sin internet: los movimientos,
las categorías y los presupuestos se guardan en el dispositivo con Hive y no hay
cuentas ni servicios externos.
