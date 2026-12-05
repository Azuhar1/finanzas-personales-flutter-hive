# Mis finanzas – Flutter y Hive

- **Autor:** Ryan Gómez
- **Curso:** COMP 2850 – Computación Móvil
- **Profesor:** Javier A. Dastas
- **Universidad:** Universidad Interamericana de Puerto Rico, Recinto de Arecibo

Mis finanzas es una aplicación móvil para registrar ingresos y gastos, revisar
los movimientos del mes, definir un presupuesto mensual y ver en qué categorías
se va el dinero. Todo se guarda en el teléfono con Hive, así que la información
sigue ahí al cerrar y volver a abrir la aplicación, aun sin internet.

## 1. Funciones

La aplicación tiene cuatro secciones y un formulario:

| Sección | Qué hace |
|---|---|
| Inicio | Ingresos, gastos y balance del mes, y los últimos cinco movimientos |
| Historial | Búsqueda por descripción o categoría, filtros por tipo y categoría, editar y eliminar |
| Presupuesto | Límite del mes, cantidad gastada, disponible o exceso y barra de progreso |
| Reportes | Barras de gastos por categoría y comparación con el mes anterior |
| Nuevo/editar movimiento | Tipo, cantidad, categoría, fecha y descripción opcional |

### Reglas de negocio

- Una sola moneda: USD.
- Las cantidades deben ser positivas y tener hasta dos decimales. Se acepta
  punto o coma como separador decimal; no se aceptan separadores de miles.
- El dinero se guarda como centavos enteros ($12.35 se guarda como 1235) para
  evitar errores de redondeo.
- El importe siempre es positivo; el tipo (ingreso o gasto) decide su efecto en
  el balance.
- El balance es del mes (ingresos menos gastos), no un saldo acumulado.
- El presupuesto solo cuenta gastos. Si se pasa del límite, la aplicación avisa
  pero deja seguir registrando.
- El selector de mes afecta las cuatro secciones; la búsqueda y los filtros
  solo afectan el historial.
- Se pueden añadir categorías, pero no renombrarlas ni borrarlas. «Todas» es un
  nombre reservado y no se aceptan duplicados (sin importar mayúsculas).
- Antes de eliminar se pide confirmación. Al editar se conserva el mismo
  identificador, así que no se duplica el registro.
- El presupuesto se guarda por año y mes. Si un mes no tiene presupuesto se
  muestra un mensaje en vez de dividir entre cero.

## 2. Versiones y plataforma probada

- Flutter 3.47.5 (canal stable), Dart 3.13.4
- hive 2.2.3 y hive_flutter 1.1.0 (versiones fijadas en `pubspec.lock`)
- Probado en: emulador Android Pixel 10 (Android 17, API 37)
- Computadora: Windows 11, Visual Studio Code

Más detalles en [docs/entorno.md](docs/entorno.md).

## 3. Cómo ejecutarlo desde un clon limpio

```
git clone https://github.com/Azuhar1/finanzas-personales-flutter-hive.git
cd finanzas-personales-flutter-hive
flutter pub get
flutter run
```

Si hay más de un dispositivo conectado, usa `flutter devices` y luego
`flutter run -d ID_DEL_DISPOSITIVO`.

## 4. Estructura del proyecto

```
lib/
  main.dart            Inicia Hive, abre las cajas y arranca la app
  domain.dart          Modelo Movement y cálculos (centavos, totales, mes)
  store.dart           FinanceStore: lee y escribe en las cajas de Hive
  home.dart            Pantalla principal con Inicio, Historial, Presupuesto y Reportes
  movement_form.dart   Formulario para crear o editar un movimiento
test/
  domain_test.dart     Pruebas de conversión a centavos y cálculos
  store_test.dart      Pruebas de CRUD, persistencia y categorías
  widget_test.dart     Prueba de interfaz: registrar y editar un gasto
docs/
  entorno.md           Entorno, versiones y dispositivo
  diseno.md            Bocetos e historias de usuario
  bocetos/             Bocetos a mano de las pantallas
  pruebas-manuales.md  Registro de pruebas manuales M01–M14
  reflexion.md         Reflexión individual
  capturas/            Capturas de la aplicación
```

Las pantallas no tocan Hive directamente: todo pasa por `FinanceStore`
(`store.dart`), y los cálculos están en `domain.dart`, separados de la
interfaz.

### Las dos cajas de Hive

| Caja | Clave | Valor |
|---|---|---|
| `movements_v1` | número entero que genera Hive | mapa del movimiento: tipo, centavos, categoría, fecha y nota |
| `settings_v1` | `categories` | lista de categorías |
| `settings_v1` | `budget:AAAA-MM` (por ejemplo `budget:2026-12`) | presupuesto del mes en centavos |

Los movimientos se guardan como mapas (`toMap`/`fromMap`), sin adaptadores
generados. Al crear se usa `add`, que genera una clave nueva; al editar se usa
`put` con la misma clave, por eso la edición no duplica. La interfaz escucha
las dos cajas (`box.listenable()`) y se vuelve a dibujar cuando cambian.

## 5. Análisis y pruebas

Resultados del 29 de noviembre de 2026 en Windows 11 con Flutter 3.47.5:

```
PS> dart format lib test
Formatted lib\domain.dart
Formatted lib\home.dart
Formatted lib\main.dart
Formatted lib\movement_form.dart
Formatted lib\store.dart
Formatted test\domain_test.dart
Formatted test\store_test.dart
Formatted test\widget_test.dart
Formatted 8 files (8 changed) in 0.11 seconds.

PS> flutter analyze
Analyzing finanzas_personales...
No issues found! (ran in 46.2s)

PS> flutter test
00:04 +6: All tests passed!
```

`dart format` cambió los 8 archivos porque el código de referencia de la guía
viene de un proyecto con `sdk: '>=3.3.0 <4.0.0'`, que usa el estilo anterior del
formateador. Este proyecto se creó con `sdk: ^3.13.4`, que usa el estilo nuevo.
Solo cambiaron la sangría y los saltos de línea, no la lógica, y las pruebas se
corrieron después de formatear.

Pruebas automatizadas:

- `domain_test.dart`: convierte dinero a centavos sin punto flotante; filtra por
  año y mes, calcula el balance y agrupa solo gastos; el modelo conserva sus
  datos al pasar a mapa y volver.
- `store_test.dart`: CRUD y persistencia después de cerrar y volver a abrir
  Hive; rechaza categorías duplicadas y el nombre reservado.
- `widget_test.dart`: registra un gasto desde el formulario y lo edita desde el
  historial.

Las pruebas manuales M01–M14 están en
[docs/pruebas-manuales.md](docs/pruebas-manuales.md).

## 6. Capturas

| Inicio | Formulario | Historial con filtros |
|---|---|---|
| ![Inicio](docs/capturas/inicio.png) | ![Formulario](docs/capturas/formulario.png) | ![Historial](docs/capturas/historial-filtros.png) |

| Presupuesto | Reportes |
|---|---|
| ![Presupuesto](docs/capturas/presupuesto.png) | ![Reportes](docs/capturas/reportes.png) |

## 7. Limitaciones y mejoras futuras

Limitaciones:

- Los datos viven solo en el teléfono. Si se desinstala la aplicación, se
  pierden; no hay respaldo, sincronización ni cifrado.
- Las categorías no se pueden renombrar ni borrar.
- Hay un solo presupuesto general por mes, no uno por categoría.
- Los nombres de los meses y las fechas se muestran en formato numérico.

Mejoras futuras:

- Exportar e importar los movimientos en CSV o JSON como respaldo.
- Presupuesto por categoría.
- Gastos recurrentes (por ejemplo, renta o teléfono cada mes).
- Mostrar los ingresos en verde y los gastos en rojo para leer la lista más
  rápido.

## 8. Créditos y fuentes

El código de la aplicación y de las pruebas sigue la implementación de
referencia del anexo de la guía *Tutorial de finanzas personales con Flutter y
Hive* del curso COMP 2850 (Prof. Javier A. Dastas). La construí por etapas a
partir de ese anexo, le añadí los comentarios de cada archivo y la verifiqué con
las pruebas automatizadas y manuales de este repositorio.

También usé Claude, un asistente de IA de Anthropic, como apoyo: me ayudó a
transcribir y comentar el código del anexo, a correr las pruebas en el emulador
y a redactar borradores de la documentación. Revisé el resultado antes de
entregarlo.

Fuentes consultadas:

- Anthropic. (2026). *Claude* (Opus 5.5) [Modelo de lenguaje grande].
  https://claude.ai
- Dart. (s. f.). *dart format*. https://dart.dev/tools/dart-format
- Flutter. (s. f.). *Flutter documentation*. https://docs.flutter.dev/
- GitHub. (s. f.). *Adding locally hosted code to GitHub*.
  https://docs.github.com/en/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github
- Hive. (s. f.). *hive 2.2.3*. pub.dev. https://pub.dev/packages/hive/versions/2.2.3
- Hive. (s. f.). *hive_flutter 1.1.0*. pub.dev. https://pub.dev/packages/hive_flutter/versions/1.1.0

## 9. Video y entrega

- Video de presentación: [Mis finanzas – Proyecto final COMP 2850](https://youtu.be/nL5hZQSH4No)
- Etiqueta de entrega: [`v1.0.0`](https://github.com/Azuhar1/finanzas-personales-flutter-hive/releases/tag/v1.0.0)
