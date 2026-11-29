# Reflexión individual

**Ryan Gómez – COMP 2850 – Computación Móvil**

## Estado de interfaz y datos persistentes

En mi solución, el estado de interfaz es lo que la pantalla necesita mientras
la app está abierta: el mes elegido, la pestaña activa, el texto de búsqueda y
los filtros de tipo y categoría. Esas variables viven en `_HomePageState` y se
pierden al cerrar la app, que es lo esperado. Los datos persistentes son los
movimientos, las categorías y los presupuestos. Esos se guardan en Hive, en las
cajas `movements_v1` y `settings_v1`, y solo se leen o escriben a través de
`FinanceStore`. Lo comprobé en la prueba M10: cerré el proceso desde Recientes,
abrí la app otra vez y los movimientos, el presupuesto y la categoría nueva
seguían ahí, pero el mes volvió al actual y los filtros se limpiaron.

## Cómo evité errores en importes y duplicados

Para los importes, `parseCents` solo acepta números positivos con hasta dos
decimales, con punto o coma, y los convierte a centavos enteros. Así $12.35 se
guarda como 1235 y no hay errores de redondeo como los que da `double`. El
formulario muestra el error y no deja guardar con valores como `abc`, `0`, `-5`
o `2.345` (prueba M03). Además, `FinanceStore.save` vuelve a validar el
movimiento antes de escribirlo.

Para no duplicar al editar, un movimiento nuevo se guarda con `add`, que genera
una clave nueva, y uno editado se guarda con `put` usando su mismo `id`. En M04
cambié Alimentación de $85.00 a $90.00 y seguían siendo cuatro movimientos. La
variable `saving` también desactiva el botón mientras se guarda, para que dos
toques seguidos no creen dos registros.

## Un error que encontré

Al correr las pruebas desde el panel de Testing de VS Code con depuración, la
ejecución se detuvo tres veces en `store.dart`, en líneas como
`throw ArgumentError('Usa entre 1 y 40 caracteres.')`. Primero pensé que el
código de categorías tenía un error. Lo reproduje volviendo a correr
`store_test.dart` en modo depuración y siempre se detenía en los mismos
`throw`. Al leer la prueba entendí que esas excepciones son las que la prueba
espera (`throwsArgumentError`) y que el depurador se detiene en cualquier
excepción. Lo comprobé corriendo las pruebas sin depuración: pasaron 6 de 6 sin
detenerse.

También tuve un problema con el entorno: el emulador se quedaba en «Booting» y
`flutter devices` lo mostraba como *offline*. El Administrador de tareas tenía
cientos de procesos `adb.exe` atascados. Después de reiniciar la computadora,
el emulador arrancó normal y la app corrió.

## Respaldo o sincronización

Como los movimientos ya se guardan como mapas (`toMap`/`fromMap`), lo más
sencillo sería exportar las dos cajas a un archivo JSON y permitir importarlo
en otro teléfono. Para sincronizar de verdad necesitaría un servidor, por
ejemplo Firebase. También cambiaría las claves numéricas de Hive por
identificadores únicos (UUID) y añadiría a cada movimiento la fecha de su
última modificación. Así podría saber cuál versión es la más reciente cuando
el mismo registro cambie en dos dispositivos.
