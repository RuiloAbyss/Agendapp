// [NUEVO CONTENIDO para: personas.dart]

import 'package:flutter/material.dart';
// Importamos el nuevo servicio de Firebase
import 'package:u3_ejercicio2_tablasconforarea/firebase_services.dart';
import 'package:u3_ejercicio2_tablasconforarea/persona.dart';
import 'package:u3_ejercicio2_tablasconforarea/forms/persona_form.dart';

class Personas extends StatefulWidget {
  const Personas({super.key});

  @override
  State<Personas> createState() => PersonasState();
}

class PersonasState extends State<Personas> {
  // Ya no necesitamos 'refrescarLista' ni '_personasFuture'.
  // StreamBuilder lo hace automático.

  Future<void> _confirmarEliminar(String id, String nombre) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('¿Estás seguro de que deseas eliminar a $nombre?'),
                const Text('Esto también eliminará todas sus citas asociadas.'),
              ],
            ),
          ),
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
                await FirebaseService.eliminarPersona(id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Persona $nombre eliminada.'))
                );
                // No se necesita refrescarLista()
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cambiamos FutureBuilder por StreamBuilder
    return StreamBuilder<List<Persona>>(
      stream: FirebaseService.mostrarPersonas(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No hay contactos registrados.'));
        }

        // ¡Los datos están aquí y se actualizan solos!
        final personas = snapshot.data!;

        return ListView.builder(
          itemCount: personas.length,
          itemBuilder: (context, index) {
            final persona = personas[index];
            return Card(
              margin: const EdgeInsets.all(8.0),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(persona.nombre),
                subtitle: Text(persona.telefono),
                trailing: PopupMenuButton<String>(
                  onSelected: (String result) async {
                    if (result == 'editar') {
                      // Navegar al formulario para edición
                      await Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => PersonaForm(persona: persona))
                      );
                      // No se necesita refrescar
                    } else if (result == 'eliminar' && persona.id != null) {
                      // Usamos el ID (String)
                      await _confirmarEliminar(persona.id!, persona.nombre);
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
            );
          },
        );
      },
    );
  }
}