# Registro de pruebas manuales

- Dispositivo: emulador Android Pixel 10 (Android 17, API 37), Android Studio
  Device Manager
- Flutter 3.47.5 / Dart 3.13.4, ejecutado desde Visual Studio Code
- Fecha de ejecución: 29 de noviembre de 2026
- Datos ficticios de la guía: ingreso de $1500.00 (Salario); gastos de $85.00
  (Alimentación), $40.00 (Transporte) y $450.00 (Vivienda) en noviembre de 2026;
  $30.00 de Transporte el 14/10/2026; presupuesto de $600.00

| Caso | Acción | Resultado esperado | Resultado real | Estado |
|---|---|---|---|---|
| M01 | Abrir instalación vacía | Ceros y mensajes claros; sin errores | Inicio mostró $0.00 en ingresos, gastos y balance con «Todavía no hay movimientos en este mes». Historial: «No hay movimientos que coincidan con los filtros». Presupuesto: «Aún no has definido un presupuesto para este mes». No hubo errores. | Aprobado |
| M02 | Registrar ingreso y gasto | Historial y resumen se actualizan | Registré los cuatro movimientos de la guía. Inicio mostró ingresos $1500.00, gastos $575.00 y balance $925.00; el historial mostró los cuatro. | Aprobado |
| M03 | Introducir vacío, 0, -5, abc y 2.345 | Rechaza cantidades inválidas | Los cinco valores mostraron «Escribe una cantidad positiva con hasta 2 decimales.» y no se guardó nada. | Aprobado |
| M04 | Editar un gasto | Cambian importe y totales; no se duplica | Cambié Alimentación de $85.00 a $90.00. Siguieron 4 movimientos; gastos $580.00 y balance $920.00. | Aprobado |
| M05 | Cancelar y confirmar eliminación | Conserva al cancelar; borra al confirmar | Con «Cancelar» el gasto siguió en la lista. Con «Eliminar» desapareció; gastos $490.00 y balance $1010.00. Después lo volví a registrar con $85.00. | Aprobado |
| M06 | Filtrar por tipo, categoría y texto | Muestra solamente coincidencias del mes | «super» mostró solo Alimentación. Tipo gasto: 3 movimientos. Gasto + Transporte + «gas»: solo Transporte $40.00 de noviembre; el de octubre no apareció. | Aprobado |
| M07 | Añadir categoría y repetir su nombre | Guarda la primera; rechaza el duplicado | «Mascotas» se añadió y apareció en el formulario. «mascotas» mostró «La categoría ya existe.» | Aprobado |
| M08 | Definir y superar presupuesto | Calcula disponible/exceso y avisa | Con $500.00: exceso $75.00, 115.0 % y «Has superado el presupuesto». Con $600.00: disponible $25.00 y 95.8 %. | Aprobado |
| M09 | Cambiar de mes y de año | No mezcla movimientos ni presupuestos | 2026-10 mostró solo el Transporte de $30.00 y sin presupuesto. 2026-12 sin presupuesto. 2025-11 en ceros y sin presupuesto. | Aprobado |
| M10 | Cerrar proceso y volver a abrir | Conserva movimientos, categoría y presupuesto | Cerré la app desde Recientes (DevTools quedó «Not Connected») y la abrí desde el menú de apps. Seguían los movimientos, el presupuesto de $600.00 y la categoría Mascotas. | Aprobado |
| M11 | Activar modo avión y usar la aplicación | Permite consultar, crear, editar y eliminar | Con modo avión creé «Otros $5.00», lo edité a $6.00 y lo eliminé; también consulté Presupuesto. Todo funcionó. | Aprobado |
| M12 | Ver reportes sin gastos | Estado vacío; no divide entre cero | Reportes mostró «Registra un gasto para ver la gráfica.» y $0.00 en los dos meses, sin errores. | Aprobado |
| M13 | Abrir teclado en teléfono pequeño | Permite desplazarse hasta Guardar | Giré el emulador a horizontal (poca altura) y escribí en Cantidad; el formulario se desplazó hasta Guardar. Nota: el emulador usa el teclado de la computadora, así que no apareció el teclado en pantalla. | Aprobado con nota |
| M14 | Crear y editar con otra fecha | El registro aparece en el mes correspondiente | El Transporte del 14/10/2026 aparece solo en 2026-10. Un gasto de Mascotas creado el 29/11 y editado al 05/12/2026 pasó de noviembre a diciembre. | Aprobado |

## Comprobación de cálculos con los datos de la guía

| Dato | Esperado | Obtenido |
|---|---|---|
| Ingresos del mes | $1500.00 | $1500.00 |
| Gastos del mes | $575.00 | $575.00 |
| Balance del mes | $925.00 | $925.00 |
| Presupuesto $600.00 | $25.00 disponibles, 95.8 % usado | $25.00, 95.8 % |
| Vivienda / Alimentación / Transporte | 78.3 % / 14.8 % / 7.0 % | 78.3 % / 14.8 % / 7.0 % |
| Mes anterior y diferencia | $30.00; $545.00 | $30.00; $545.00 |
| Alimentación de $85.00 a $90.00 | Gastos $580.00; balance $920.00 | $580.00; $920.00 |
| Eliminar ese gasto editado | Gastos $490.00; balance $1010.00 | $490.00; $1010.00 |

## Evidencia

Capturas tomadas con el botón de captura del emulador durante estas pruebas:

| Captura | Muestra |
|---|---|
| [inicio.png](capturas/inicio.png) | M02: totales del mes y últimos movimientos |
| [formulario.png](capturas/formulario.png) | Formulario de nuevo ingreso |
| [historial-filtros.png](capturas/historial-filtros.png) | M06: gasto + Transporte + «gas» |
| [presupuesto.png](capturas/presupuesto.png) | M08: $25.00 disponibles, 95.8 % |
| [reportes.png](capturas/reportes.png) | Gastos por categoría y comparación con octubre |

## Comandos ejecutados

```
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```
