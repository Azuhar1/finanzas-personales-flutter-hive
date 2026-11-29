// Ryan Gómez
// COMP 2850 – Computación Móvil
// Proyecto Final – Mis finanzas (Flutter y Hive)
// Fecha: 6 de diciembre de 2026
//
// Repositorio de datos: es la única parte que lee y escribe en Hive.
// Las pantallas llaman a estos métodos en vez de usar las cajas directamente.

import 'package:hive_flutter/hive_flutter.dart';

import 'domain.dart';

class FinanceStore {
  FinanceStore(this.movements, this.settings);

  // Variables: movements guarda los movimientos (clave entera -> mapa);
  // settings guarda las categorías y los presupuestos por mes.
  final Box<dynamic> movements;
  final Box<dynamic> settings;

  // Salida: todos los movimientos, del más reciente al más antiguo.
  List<Movement> get all =>
      movements.keys
          .map((key) => Movement.fromMap(key as int, movements.get(key) as Map))
          .toList()
        ..sort((a, b) {
          final byDate = b.date.compareTo(a.date);
          return byDate != 0 ? byDate : b.id!.compareTo(a.id!);
        });

  // Salida: las categorías guardadas, o las predeterminadas si no hay ninguna.
  List<String> get categories => List<String>.from(
    settings.get(
      'categories',
      defaultValue: <String>[
        'Alimentación',
        'Transporte',
        'Vivienda',
        'Salud',
        'Entretenimiento',
        'Salario',
        'Otros',
      ],
    ) as List,
  );

  // Entrada: el nombre de la categoría nueva.
  // Proceso: valida el largo, el nombre reservado y los duplicados.
  // Salida: guarda la lista de categorías con la nueva al final.
  Future<void> addCategory(String name) async {
    final clean = name.trim();
    if (clean.isEmpty || clean.length > 40) {
      throw ArgumentError('Usa entre 1 y 40 caracteres.');
    }
    final current = categories;
    if (clean.toLowerCase() == 'todas') {
      throw ArgumentError('Todas es un nombre reservado para los filtros.');
    }
    if (current.any((c) => c.toLowerCase() == clean.toLowerCase())) {
      throw ArgumentError('La categoría ya existe.');
    }
    await settings.put('categories', [...current, clean]);
  }

  // Proceso: vuelve a validar el movimiento. Sin id lo crea con add (Hive
  // genera la clave); con id lo actualiza con put y conserva la misma clave.
  Future<void> save(Movement item) async {
    if (!['ingreso', 'gasto'].contains(item.type) ||
        item.cents <= 0 ||
        !categories.contains(item.category)) {
      throw ArgumentError('Movimiento inválido.');
    }
    if (item.id == null) {
      await movements.add(item.toMap());
    } else {
      await movements.put(item.id, item.toMap());
    }
  }

  // Proceso: elimina el movimiento por su clave.
  Future<void> delete(int id) => movements.delete(id);

  // Salida: el presupuesto del mes en centavos (0 si no hay presupuesto).
  int budget(DateTime month) =>
      settings.get('budget:${monthKey(month)}', defaultValue: 0) as int;

  // Proceso: guarda el presupuesto con la clave budget:AAAA-MM.
  Future<void> saveBudget(DateTime month, int cents) async {
    if (cents <= 0) throw ArgumentError('El presupuesto debe ser positivo.');
    await settings.put('budget:${monthKey(month)}', cents);
  }

  // Proceso: borra el presupuesto del mes indicado.
  Future<void> removeBudget(DateTime month) =>
      settings.delete('budget:${monthKey(month)}');
}
