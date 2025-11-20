// [NUEVO CONTENIDO para: firebase_services.dart]

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:u3_ejercicio2_tablasconforarea/persona.dart';
import 'package:u3_ejercicio2_tablasconforarea/cita.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- COLECCIONES ---
  static final CollectionReference _personasCollection = _db.collection('personas');
  static final CollectionReference _citasCollection = _db.collection('citas');

  // --- FUNCIONES PERSONA ---

  static Future<void> insertarPersona(Persona p) async {
    await _personasCollection.add(p.toJSON());
  }

  static Future<void> actualizarPersona(Persona p) async {
    if (p.id == null) return;
    await _personasCollection.doc(p.id).update(p.toJSON());

    // Opcional: Podrías actualizar los datos denormalizados en todas las citas,
    // pero es una operación costosa.
  }

  static Future<void> eliminarPersona(String id) async {
    // Implementación de 'ON DELETE CASCADE' manual
    final batch = _db.batch();

    // 1. Eliminar el documento de la persona
    final personaDoc = _personasCollection.doc(id);
    batch.delete(personaDoc);

    // 2. Encontrar y eliminar todas las citas asociadas
    final citasQuery = await _citasCollection.where('idpersona', isEqualTo: id).get();
    for (var doc in citasQuery.docs) {
      batch.delete(doc.reference);
    }

    // 3. Ejecutar la transacción
    await batch.commit();
  }

  static Stream<List<Persona>> mostrarPersonas() {
    return _personasCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Persona.fromFirestore(doc)).toList();
    });
  }

  // --- FUNCIONES CITA ---

  static Future<void> insertarCita(Cita c) async {
    // La 'c' que llega aquí ya debe tener los datos denormalizados
    await _citasCollection.add(c.toJSON());
  }

  static Future<void> actualizarCita(Cita c) async {
    if (c.id == null) return;
    await _citasCollection.doc(c.id).update(c.toJSON());
  }

  static Future<void> eliminarCita(String id) async {
    await _citasCollection.doc(id).delete();
  }

  static Stream<List<Cita>> mostrarCitas() {
    // Ordenamos por fecha y hora. Ya no se necesita JOIN.
    return _citasCollection
        .orderBy('fecha')
        .orderBy('hora')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Cita.fromFirestore(doc)).toList();
    });
  }
}