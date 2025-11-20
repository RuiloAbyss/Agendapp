import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'package:u3_ejercicio2_tablasconforarea/persona.dart';
import 'package:u3_ejercicio2_tablasconforarea/cita.dart';

class DB{
  static Future<Database> _conectarDB() async{
    return openDatabase(
        join ( await getDatabasesPath(), "ejercicio2.db"),
        version: 1,
        onConfigure: (db){
          return db.execute("PRAGMA foreign_key = ON"); //Permitir el uso de llaves foraneas en nuestra db
        },
        onCreate: (db, version) async{ //Es asincrona y no lleva return
          await db.execute(
              "CREATE TABLE PERSONA("
              "IDPERSONA INTEGER PRIMARY KEY AUTOINCREMENT, "
              "NOMBRE TEXT, "
              "TELEFONO TEXT"
              ")"
          );
          await db.execute(
              "CREATE TABLE CITA("
              "IDCITA INTEGER PRIMARY KEY AUTOINCREMENT, "
              "LUGAR TEXT, "
              "FECHA TEXT, "
              "HORA TEXT, "
              "ANOTACIONES, "
              "IDPERSONA INTEGER, "
              "FOREIGN KEY (IDPERSONA) REFERENCES PERSONA(IDPERSONA) "
              "ON DELETE CASCADE ON UPDATE CASCADE" //ESTO PERMITE QUE CUANDO ELIMINAS LA FOREIGN KEY BORRA TODAS SUS INTEGRACIONES
              ")"
          );
        }
    );
  }
//FUNCIONES PERSONA
  static Future<int> insertarPersona(Persona p) async{
    Database base = await _conectarDB();
    return base.insert("PERSONA", p.toJSON());
  }

  static Future<int> eliminarPersona(int idpersona) async{
    Database base = await _conectarDB();
    return base.delete("PERSONA", where: "IDPERSONA=?", whereArgs: [idpersona]);
  }

  static Future<int> actualizarPersona(Persona p) async{
    Database base = await _conectarDB();
    return base.update("PERSONA", p.toJSON(), where: "IDPERSONA=?", whereArgs: [p.idpersona]);
  }

  static Future <List<Persona>> mostrarPersonas() async {
    Database base = await _conectarDB();
    List<Map<String, dynamic>> temp = await base.query("PERSONA");

      return List.generate(temp.length,
          (contador){
            return Persona(
              idpersona: temp[contador]['IDPERSONA'],
              nombre: temp[contador]['NOMBRE'],
              telefono: temp[contador]['TELEFONO']
            );
          }
      );
  }

//FUNCIONES CITA
  static Future<int> insertarCita(Cita c) async{
    Database base = await _conectarDB();
    return base.insert("CITA", c.toJSON());
  }

  static Future<int> eliminarCita(int idcita) async{
    Database base = await _conectarDB();
    return base.delete("CITA", where: "IDCITA=?", whereArgs: [idcita]);
  }

  static Future<int> actualizarCita(Cita c) async{
    Database base = await _conectarDB();
    return base.update("CITA", c.toJSON(), where: "IDCITA=?", whereArgs: [c.idcita]);
  }

  static Future <List<Map<String, dynamic>>> mostrarCitas() async {
    Database base = await _conectarDB();
    List<Map<String, dynamic>> temp = await base.rawQuery(
        "SELECT C.*, P.NOMBRE, P.TELEFONO "
            "FROM CITA C INNER JOIN PERSONA P ON C.IDPERSONA = P.IDPERSONA "
            "ORDER BY C.FECHA, C.HORA"
    );
    return temp;
  }
}