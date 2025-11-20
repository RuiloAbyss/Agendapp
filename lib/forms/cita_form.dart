// [NUEVO CONTENIDO para: cita_form.dart]

import 'package:flutter/material.dart';
// Importamos el nuevo servicio de Firebase
import 'package:u3_ejercicio2_tablasconforarea/firebase_services.dart';
import 'package:u3_ejercicio2_tablasconforarea/cita.dart';
import 'package:u3_ejercicio2_tablasconforarea/persona.dart';
import 'package:intl/intl.dart';

class CitaForm extends StatefulWidget {
  final Cita? cita; // Nullable para INSERTAR, not null para EDITARLA
  const CitaForm({super.key, this.cita}); // 'required' quitado

  @override
  State<CitaForm> createState() => _CitaFormState();
}

class _CitaFormState extends State<CitaForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _lugarController;
  late TextEditingController _fechaController;
  late TextEditingController _horaController;
  late TextEditingController _anotacionesController;

  String? _selectedPersonaId; // Para la FK (ahora es String)

  // Usamos un Stream para las personas
  late Stream<List<Persona>> _personasStream;
  List<Persona> _personas = []; // Lista local para guardar los datos del stream

  @override
  void initState() {
    super.initState();
    _personasStream = FirebaseService.mostrarPersonas();

    _lugarController = TextEditingController(text: widget.cita?.lugar ?? '');
    _fechaController = TextEditingController(text: widget.cita?.fecha ?? '');
    _horaController = TextEditingController(text: widget.cita?.hora ?? '');
    _anotacionesController = TextEditingController(text: widget.cita?.anotaciones ?? '');

    // Inicializar la ID (String) si estamos editando
    _selectedPersonaId = widget.cita?.idpersona;
  }

  @override
  void dispose() {
    _lugarController.dispose();
    _fechaController.dispose();
    _horaController.dispose();
    _anotacionesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _fechaController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _horaController.text = picked.format(context);
      });
    }
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate() && _selectedPersonaId != null) {

      // --- LÓGICA DE DENORMALIZACIÓN ---
      // Buscar la persona seleccionada en nuestra lista local
      final Persona? selectedPersona = _personas.firstWhere(
            (p) => p.id == _selectedPersonaId,
        orElse: () => Persona(id: '', nombre: 'Error', telefono: 'Error'), // Fallback
      );

      if (selectedPersona == null || selectedPersona.id == '') {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: No se pudo encontrar el contacto.'))
        );
        return;
      }

      final nuevaCita = Cita(
        id: widget.cita?.id, // ID (String) para editar
        lugar: _lugarController.text,
        fecha: _fechaController.text,
        hora: _horaController.text,
        anotaciones: _anotacionesController.text,
        idpersona: _selectedPersonaId!, // Se usa el ID (String) seleccionado
        // Guardamos los datos duplicados
        nombrePersona: selectedPersona.nombre,
        telefonoPersona: selectedPersona.telefono,
      );

      if (widget.cita == null) {
        // Insertar
        await FirebaseService.insertarCita(nuevaCita);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cita agendada exitosamente!'))
        );
      } else {
        // Actualizar
        await FirebaseService.actualizarCita(nuevaCita);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cita actualizada exitosamente!'))
        );
      }
      Navigator.of(context).pop(); // Cierra formulario
    } else if (_selectedPersonaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debe seleccionar un contacto!'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.cita != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Cita' : 'Nueva Cita'),
        backgroundColor: Colors.green.shade500,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Selector de Contacto (FK) - Ahora con StreamBuilder
              StreamBuilder<List<Persona>>(
                stream: _personasStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text("No hay contactos. Agregue uno primero.");
                  }

                  // Guardamos la lista de personas para usarla en _guardar()
                  _personas = snapshot.data!;

                  // Si no hay ID seleccionado Y la lista no está vacía, selecciona el primero
                  if (_selectedPersonaId == null && _personas.isNotEmpty) {
                    // Verificamos si el ID de edición (si existe) es válido
                    if (widget.cita != null && _personas.any((p) => p.id == widget.cita!.idpersona)) {
                      _selectedPersonaId = widget.cita!.idpersona;
                    } else if (widget.cita == null) {
                      _selectedPersonaId = _personas.first.id;
                    }
                  }

                  return DropdownButtonFormField<String>( // Cambiado a String
                    decoration: const InputDecoration(
                      labelText: 'Contacto (Persona)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_pin_circle),
                    ),
                    value: _selectedPersonaId,
                    items: _personas.map((Persona persona) {
                      return DropdownMenuItem<String>( // Cambiado a String
                        value: persona.id, // Usamos el ID (String)
                        child: Text('${persona.nombre} (${persona.telefono})'),
                      );
                    }).toList(),
                    onChanged: (String? newValue) { // Cambiado a String
                      setState(() {
                        _selectedPersonaId = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'Seleccione un contacto' : null,
                  );
                },
              ),
              const SizedBox(height: 20),
              // Lugar
              TextFormField(
                controller: _lugarController,
                decoration: const InputDecoration(
                  labelText: 'Lugar',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.place),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese un lugar';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Fecha
              TextFormField(
                controller: _fechaController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Fecha',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Seleccione una fecha' : null,
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 20),
              // Hora
              TextFormField(
                controller: _horaController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Hora',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.access_time),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Seleccione una hora' : null,
                onTap: () => _selectTime(context),
              ),
              const SizedBox(height: 20),
              // Anotaciones
              TextFormField(
                controller: _anotacionesController,
                decoration: const InputDecoration(
                  labelText: 'Anotaciones',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              // Btn Guardar
              ElevatedButton.icon(
                onPressed: _guardar,
                icon: Icon(isEditing ? Icons.save : Icons.add_alarm),
                label: Text(isEditing ? 'Guardar Cambios' : 'Agendar Cita'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade500,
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