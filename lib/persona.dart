// [NUEVO CONTENIDO para: persona.dart]

import 'package:cloud_firestore/cloud_firestore.dart';

class Persona {
  String? id; // ID del documento de Firestore
  String nombre;
  String telefono;

  Persona({
    this.id,
    required this.nombre,
    required this.telefono,
  });

  // Constructor desde un Snapshot de Firestore
  factory Persona.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Persona(
      id: doc.id, // Asigna el ID del documento
      nombre: data['nombre'] ?? '',
      telefono: data['telefono'] ?? '',
    );
  }

  // Mapa para enviar a Firestore
  Map<String, dynamic> toJSON() {
    return {
      'nombre': nombre,
      'telefono': telefono,
    };
  }
}