// Ryan Gómez
// COMP 2850 – Computación Móvil
// Proyecto Final – Mis finanzas (Flutter y Hive)
// Fecha: 6 de diciembre de 2026
//
// Formulario para crear o editar un movimiento. El mismo formulario sirve para
// ambos casos: si recibe un movimiento, carga sus datos y conserva su id.

import 'package:flutter/material.dart';
import 'domain.dart';
import 'store.dart';

class MovementForm extends StatefulWidget {
  const MovementForm(
      {super.key, required this.store, this.item, required this.initialDate});
  final FinanceStore store;
  final Movement? item; // null = movimiento nuevo
  final DateTime initialDate;

  @override
  State<MovementForm> createState() => _MovementFormState();
}

class _MovementFormState extends State<MovementForm> {
  // Variables: la llave del formulario, los controladores de texto y los
  // valores elegidos. saving evita guardar dos veces mientras se espera.
  final formKey = GlobalKey<FormState>();
  late final TextEditingController amount;
  late final TextEditingController note;
  late String type;
  late String category;
  late DateTime date;
  bool saving = false;

  // Entrada: el movimiento a editar, si existe.
  // Proceso: precarga los campos o deja valores iniciales para uno nuevo.
  @override
  void initState() {
    super.initState();
    final item = widget.item;
    amount = TextEditingController(
        text: item == null
            ? ''
            : '${item.cents ~/ 100}.${(item.cents % 100).toString().padLeft(2, '0')}');
    note = TextEditingController(text: item?.note ?? '');
    type = item?.type ?? 'gasto';
    category = item?.category ?? widget.store.categories.first;
    date = item?.date ?? widget.initialDate;
  }

  // Proceso: libera los controladores al cerrar la pantalla.
  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  // Proceso: valida, guarda con el repositorio y cierra el formulario.
  // Salida: si falla, muestra un SnackBar y deja el formulario abierto.
  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await widget.store.save(Movement(
        id: widget.item?.id,
        type: type,
        cents: parseCents(amount.text)!,
        category: category,
        date: date,
        note: note.text.trim(),
      ));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar. Intenta otra vez.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.item == null
                ? 'Nuevo movimiento'
                : 'Editar movimiento')),
        body: Form(
          key: formKey,
          // ListView permite desplazarse cuando aparece el teclado.
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Entrada: tipo de movimiento.
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: const [
                  DropdownMenuItem(value: 'ingreso', child: Text('Ingreso')),
                  DropdownMenuItem(value: 'gasto', child: Text('Gasto')),
                ],
                onChanged: saving ? null : (v) => setState(() => type = v!),
              ),
              // Entrada: cantidad, validada con parseCents.
              TextFormField(
                controller: amount,
                enabled: !saving,
                decoration: const InputDecoration(
                    labelText: 'Cantidad en USD',
                    helperText: 'Ejemplo: 125.50. Sin separadores de miles.'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => parseCents(v ?? '') == null
                    ? 'Escribe una cantidad positiva con hasta 2 decimales.'
                    : null,
              ),
              // Entrada: categoría.
              DropdownButtonFormField<String>(
                initialValue: category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: widget.store.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged:
                    saving ? null : (v) => setState(() => category = v!),
              ),
              // Entrada: fecha con showDatePicker (2000 a 2100).
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Fecha'),
                subtitle: Text(shortDate(date)),
                trailing: const Icon(Icons.calendar_month),
                onTap: saving
                    ? null
                    : () async {
                        final selected = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100, 12, 31),
                        );
                        if (selected != null && mounted) {
                          setState(() => date = selected);
                        }
                      },
              ),
              // Entrada: descripción opcional (hasta 120 caracteres).
              TextFormField(
                controller: note,
                enabled: !saving,
                maxLength: 120,
                decoration:
                    const InputDecoration(labelText: 'Descripción (opcional)'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: saving ? null : save,
                  child: Text(saving ? 'Guardando…' : 'Guardar')),
            ],
          ),
        ),
      );
}
