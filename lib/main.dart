// Ryan Gómez
// COMP 2850 – Computación Móvil
// Proyecto Final – Mis finanzas (Flutter y Hive)
// Fecha: 6 de diciembre de 2026
//
// Punto de entrada: inicia Hive, abre las dos cajas y muestra la aplicación.

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'home.dart';
import 'store.dart';

// Proceso: abre los datos locales antes de mostrar la interfaz. Si fallan,
// muestra un mensaje en vez de cerrar la aplicación.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    final movements = await Hive.openBox<dynamic>('movements_v1');
    final settings = await Hive.openBox<dynamic>('settings_v1');
    runApp(FinanceApp(store: FinanceStore(movements, settings)));
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No se pudieron abrir los datos locales. '
                'Cierra y vuelve a abrir la aplicación.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Widget raíz: recibe el repositorio y se lo pasa a la pantalla principal.
class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key, required this.store});
  final FinanceStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Mis finanzas',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true,
    ),
    home: HomePage(store: store),
  );
}
