// [NUEVO CONTENIDO para: home.dart]

import 'package:flutter/material.dart';
import 'package:u3_ejercicio2_tablasconforarea/forms/cita_form.dart';
import 'package:u3_ejercicio2_tablasconforarea/forms/persona_form.dart';
import 'package:u3_ejercicio2_tablasconforarea/pages/citas.dart';
import 'package:u3_ejercicio2_tablasconforarea/pages/personas.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _index = 0;

  // ¡Ya no necesitamos las GlobalKey ni refrescarLista!
  // final GlobalKey<CitasState> _citasKey = GlobalKey<CitasState>();
  // final GlobalKey<PersonasState> _personasKey = GlobalKey<PersonasState>();

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Agendapp"),
        centerTitle: true,
        backgroundColor: Colors.amber.shade600,
        titleTextStyle: TextStyle(color: Colors.amber.shade50, fontSize: 25, fontWeight: FontWeight.w700),
        leading: Icon(Icons.auto_awesome, size: 30, color: Colors.amber.shade100),
      ), //APPBAR

      body: content(), //BODY

      floatingActionButton: PopupMenuButton<int>(
        offset: const Offset(-0, -50),
        itemBuilder: (context) => [
          PopupMenuItem(
              value: 1,
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.green),
                  SizedBox(width: 10),
                  Text("Agendar Cita"),
                ],
              )
          ),
          PopupMenuItem(
              value: 2,
              child: Row(
                children: [
                  Icon(Icons.person_add, color: Colors.blue),
                  SizedBox(width: 10),
                  Text("Agregar Contacto"),
                ],
              )
          ),
        ],
        onSelected: (value) async{
          if (value == 1) { // Agendar Cita
            await Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CitaForm(cita: null))
            );
          } else if (value == 2){ // Agregar Contacto
            await Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const PersonaForm(persona: null))
            );
          }
          // ¡Ya no hay que llamar a refrescar! Se actualiza solo.
          // _citasKey.currentState?.refrescarLista();
          // _personasKey.currentState?.refrescarLista();
        },
        child: Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green.shade500,
          ),
          child: const Icon(
            Icons.add,
            color: Colors.white,
            size: 40,
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "Citas"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Contactos"),
        ],
        onTap: (x) {
          setState(() {
            _index = x;
          });
        },
        backgroundColor: Colors.amber.shade300,
        iconSize: 40,
        unselectedItemColor: Colors.amber.shade900,
        unselectedFontSize: 16,
        selectedItemColor: Colors.white,
        selectedFontSize: 16,
      ),
    );
  }

  Widget content() {
    // Ya no pasamos las 'keys'
    switch (_index) {
      case 0:
        return Citas();
      case 1:
        return Personas();
      default:
        return Citas();
    }
  }
}