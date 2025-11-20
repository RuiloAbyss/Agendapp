// [NUEVO CONTENIDO para: citas.dart]

import 'package:flutter/material.dart';
// Importamos el nuevo servicio de Firebase
import 'package:u3_ejercicio2_tablasconforarea/firebase_services.dart';
import 'package:u3_ejercicio2_tablasconforarea/cita.dart';
import 'package:u3_ejercicio2_tablasconforarea/forms/cita_form.dart';
import 'package:intl/intl.dart';

class Citas extends StatefulWidget {
  const Citas({super.key});

  @override
  State<Citas> createState() => CitasState();
}

class CitasState extends State<Citas> {
  // Ya no necesitamos 'refrescarLista' ni '_citasFuture'.
  // El Stream lo hace automático.

  Future<void> _confirmarEliminar(String id, String lugar) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que deseas eliminar la cita en $lugar?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Eliminar'),
              onPressed: () async {
                // Usamos el nuevo servicio con el ID (String)
                await FirebaseService.eliminarCita(id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Cita eliminada.'))
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Constructor de tarjetas
  Widget _buildCitaCard(Cita cita) {
    // ¡Ya no necesitamos construir un 'citaParaEditar', el objeto 'cita' ya es lo que necesitamos!
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(cita.lugar, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${cita.fecha} a las ${cita.hora}'),
            trailing: PopupMenuButton<String>(
              onSelected: (String result) async {
                if (result == 'editar') {
                  // Navegar al formulario para edición, pasando el objeto Cita
                  await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => CitaForm(cita: cita))
                  );
                  // No se necesita refrescar
                } else if (result == 'eliminar' && cita.id != null) {
                  await _confirmarEliminar(cita.id!, cita.lugar);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'editar',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'eliminar',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Eliminar'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Mostramos anotaciones si tenemos o no
          if (cita.anotaciones.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Anotaciones:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                  Text(cita.anotaciones),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          // Card hija para la información de la persona (DENORMALIZADA)
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 8.0),
            child: Card(
              color: Colors.amber.shade100,
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Contacto:', style: TextStyle(fontWeight: FontWeight.bold)),
                    // Leemos directamente del objeto Cita
                    Text(cita.nombrePersona),
                    Text(cita.telefonoPersona),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cambiamos FutureBuilder por StreamBuilder
    return StreamBuilder<List<Cita>>(
      stream: FirebaseService.mostrarCitas(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No hay citas agendadas.'));
        }

        final citasData = snapshot.data!; // ¡Ahora es una List<Cita>!

        // --- Agrupar por fecha ---
        final Map<String, List<Cita>> groupedCitas = { // Mapa de List<Cita>
          'HOY': [],
          'FUTURAS': [],
          'PASADAS': [],
        };

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        for (var cita in citasData) { // Iteramos sobre objetos Cita
          try {
            final citaDate = DateFormat('yyyy-MM-dd').parse(cita.fecha);

            if (citaDate.isAtSameMomentAs(today)) {
              groupedCitas['HOY']!.add(cita);
            } else if (citaDate.isAfter(today)) {
              groupedCitas['FUTURAS']!.add(cita);
            } else {
              groupedCitas['PASADAS']!.add(cita);
            }
          } catch (e) {
            groupedCitas['PASADAS']!.add(cita);
          }
        }
        return ListView(
          padding: const EdgeInsets.all(8.0),
          children: [
            // --- SECCIÓN HOY ---
            if (groupedCitas['HOY']!.isNotEmpty)
              ExpansionTile(
                title: Text(
                  'HOY (${groupedCitas['HOY']!.length})',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green.shade700),
                ),
                initiallyExpanded: true,
                children: groupedCitas['HOY']!
                    .map((cita) => _buildCitaCard(cita)) // Pasamos el objeto Cita
                    .toList(),
              ),
            // --- SECCIÓN FUTURAS ---
            if (groupedCitas['FUTURAS']!.isNotEmpty)
              ExpansionTile(
                title: Text(
                  'FUTURAS (${groupedCitas['FUTURAS']!.length})',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade700),
                ),
                initiallyExpanded: true,
                children: groupedCitas['FUTURAS']!
                    .map((cita) => _buildCitaCard(cita)) // Pasamos el objeto Cita
                    .toList(),
              ),
            // --- SECCIÓN PASADAS ---
            if (groupedCitas['PASADAS']!.isNotEmpty)
              ExpansionTile(
                title: Text(
                  'PASADAS (${groupedCitas['PASADAS']!.length})',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.grey.shade700),
                ),
                children: groupedCitas['PASADAS']!
                    .map((cita) => _buildCitaCard(cita)) // Pasamos el objeto Cita
                    .toList(),
              ),
          ],
        );
      },
    );
  }
}