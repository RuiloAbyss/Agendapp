// [NUEVO CONTENIDO para: cita.dart]

import 'package:cloud_firestore/cloud_firestore.dart';

class Cita {
  String? id; // ID del documento de Firestore
  String lugar;
  String fecha;
  String hora;
  String anotaciones;
  String idpersona; // ID (string) de la persona

  // --- DATOS DENORMALIZADOS (DUPLICADOS) ---
  String nombrePersona;
  String telefonoPersona;

  Cita({
    this.id,
    this.lugar = '',
    required this.fecha,
    this.hora = '',
    this.anotaciones = '',
    required this.idpersona,
    this.nombrePersona = '',   // Requerido al crear
    this.telefonoPersona = '', // Requerido al crear
  });

  // Constructor desde un Snapshot de Firestore
  factory Cita.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Cita(
      id: doc.id,
      lugar: data['lugar'] ?? '',
      fecha: data['fecha'] ?? '',
      hora: data['hora'] ?? '',
      anotaciones: data['anotaciones'] ?? '',
      idpersona: data['idpersona'] ?? '',
      // Leemos los datos duplicados
      nombrePersona: data['nombrePersona'] ?? 'Contacto no encontrado',
      telefonoPersona: data['telefonoPersona'] ?? 'N/A',
    );
  }

  // Mapa para enviar a Firestore (claves en minúscula)
  Map<String, dynamic> toJSON() {
    return {
      'lugar': lugar,
      'fecha': fecha,
      'hora': hora,
      'anotaciones': anotaciones,
      'idpersona': idpersona,
      // Guardamos los datos duplicados
      'nombrePersona': nombrePersona,
      'telefonoPersona': telefonoPersona,
    };
  }
}