// Ryan Gómez
// COMP 2850 – Computación Móvil
// Proyecto Final – Mis finanzas (Flutter y Hive)
// Fecha: 6 de diciembre de 2026
//
// Modelo de datos y cálculos puros de la aplicación. No usa Hive ni pantallas,
// por eso se puede probar por separado.

// Entrada: el texto que escribe el usuario (ejemplo: "12.35" o "12,35").
// Proceso: valida el formato y convierte la cantidad a centavos enteros.
// Salida: los centavos (12.35 -> 1235) o null si la cantidad no es válida.
int? parseCents(String text) {
  final value = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  final cents = int.parse(parts[0]) * 100 +
      (parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0);
  return cents > 0 ? cents : null;
}

// Salida: los centavos como texto en dólares (1235 -> "$12.35").
String money(int cents) {
  final absolute = cents.abs();
  return '${cents < 0 ? '-' : ''}\$${absolute ~/ 100}.'
      '${(absolute % 100).toString().padLeft(2, '0')}';
}

// Salida: la clave del mes en formato AAAA-MM (ejemplo: "2026-12").
String monthKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

// Salida: la fecha en formato dd/mm/aaaa.
String shortDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

// Un movimiento es un ingreso o un gasto. El importe siempre es positivo;
// el tipo decide si suma o resta en el balance.
class Movement {
  const Movement({
    this.id,
    required this.type,
    required this.cents,
    required this.category,
    required this.date,
    required this.note,
  });

  // Variables: id lo asigna Hive al guardar (es null antes de guardar).
  final int? id;
  final String type; // ingreso o gasto
  final int cents;
  final String category;
  final DateTime date;
  final String note;

  // Proceso: convierte el movimiento a un mapa de valores básicos para Hive.
  Map<String, Object> toMap() => {
        'type': type,
        'cents': cents,
        'category': category,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'note': note,
      };

  // Proceso: reconstruye el movimiento desde el mapa guardado y su clave.
  factory Movement.fromMap(int id, Map<dynamic, dynamic> map) => Movement(
        id: id,
        type: map['type'] as String,
        cents: map['cents'] as int,
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String,
      );
}

// Salida: solo los movimientos del mes y año indicados.
List<Movement> inMonth(Iterable<Movement> items, DateTime month) => items
    .where((m) => m.date.year == month.year && m.date.month == month.month)
    .toList();

// Salida: la suma en centavos de los movimientos de un tipo.
int total(Iterable<Movement> items, String type) =>
    items.where((m) => m.type == type).fold(0, (sum, m) => sum + m.cents);

// Salida: los gastos agrupados por categoría (categoría -> centavos).
Map<String, int> expensesByCategory(Iterable<Movement> items) {
  final result = <String, int>{};
  for (final item in items.where((m) => m.type == 'gasto')) {
    result.update(item.category, (value) => value + item.cents,
        ifAbsent: () => item.cents);
  }
  return result;
}
