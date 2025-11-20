// [NUEVO CONTENIDO para: persona_form.dart]

import 'package:flutter/material.dart';
// Importamos el nuevo servicio de Firebase
import 'package:u3_ejercicio2_tablasconforarea/firebase_services.dart';
import 'package:u3_ejercicio2_tablasconforarea/persona.dart';

class PersonaForm extends StatefulWidget {
  final Persona? persona; // Nullable para insertar, not null para editar
  const PersonaForm({super.key, this.persona}); // 'required' quitado

  @override
  State<PersonaForm> createState() => _PersonaFormState();
}

class _PersonaFormState extends State<PersonaForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _telefonoController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.persona?.nombre ?? '');
    _telefonoController = TextEditingController(text: widget.persona?.telefono ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate()) {
      final nuevaPersona = Persona(
        id: widget.persona?.id, // Mantiene el ID (String) si es edición
        nombre: _nombreController.text,
        telefono: _telefonoController.text,
      );

      if (widget.persona == null) {
        // Insertar
        await FirebaseService.insertarPersona(nuevaPersona);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contacto agregado exitosamente!'))
        );
      } else {
        // Actualizar
        await FirebaseService.actualizarPersona(nuevaPersona);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contacto actualizado exitosamente!'))
        );
      }
      Navigator.of(context).pop(); // Cierra el formulario
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.persona != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Contacto' : 'Nuevo Contacto'),
        backgroundColor: Colors.blue.shade400,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un teléfono';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _guardar,
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? 'Guardar Cambios' : 'Agregar Contacto'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade400,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}