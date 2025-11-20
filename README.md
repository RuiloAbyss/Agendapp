# Agendapp - Gestión de Contactos y Citas con SQLite

BY ABISAI RUIZ LÓPEZ

## Dependencias
```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.4.2
  intl: ^0.20.2
```

## Estructura del Proyecto
Cada archivo tiene una responsabilidad clara:

- **main.dart**: El punto de entrada de la aplicación. Simplemente inicia la app y establece Home como la pantalla principal.

- **home.dart**: Es la pantalla principal y el centro de navegación. Contiene:
  - El AppBar principal.
  - El BottomNavigationBar para cambiar entre la vista de Citas y la de Contactos.
  - El FloatingActionButton (con un PopupMenuButton) que permite navegar a los formularios de creación.
  - Las GlobalKey para refrescar las listas secundarias desde este widget padre.

- **basedatosforaneas.dart**: El manejador de la base de datos (Helper). Aquí se define:
  - La creación de las tablas PERSONA y CITA (con su FOREIGN KEY).
  - Todos los métodos CRUD (Insertar, Mostrar, Actualizar, Eliminar) para ambas tablas.
  - La consulta JOIN para obtener las citas junto con la información del contacto.

- **persona.dart**: El modelo de datos (clase) para Persona.

- **cita.dart**: El modelo de datos (clase) para Cita.

- **pages/citas.dart**: El widget (UI) que muestra la lista de citas.
  - Utiliza un FutureBuilder para cargar los datos desde DB.mostrarCitas().
  - Agrupa las citas en categorías "HOY", "FUTURAS" y "PASADAS" usando ExpansionTile (paneles desplegables).

- **pages/personas.dart**: El widget (UI) que muestra la lista de contactos.
  - Utiliza un FutureBuilder para cargar los datos desde DB.mostrarPersonas().
  - Muestra cada contacto en una Card con un ListTile y un ícono.

- **forms/cita_form.dart**: El formulario para Crear y Editar Citas.
  - Detecta si está en modo edición o creación si recibe un objeto Cita nulo o no.
  - Usa DropdownButtonFormField para cargar y seleccionar un Persona (la llave foránea).
  - Usa TextFormField con onTap para mostrar los selectores de fecha y hora.

- **forms/persona_form.dart**: El formulario para Crear y Editar Contactos.
  - Formulario simple con validación para nombre y teléfono.

## Explicación de la Interfaz
La aplicación es de una sola pantalla principal (Home) que gestiona dos vistas:

- **Vista Principal (home.dart)**:
  - Navegación Inferior: El usuario cambia entre la lista de "Citas" y la lista de "Contactos" usando el BottomNavigationBar.
  - Botón de Agregar (+): Un FloatingActionButton que, al ser presionado, muestra un menú para elegir entre "Agendar Cita" o "Agregar Contacto", llevando al formulario correspondiente.

- **Vista de Citas (pages/citas.dart)**:
  - Las citas se cargan y se agrupan automáticamente en tres secciones desplegables: HOY, FUTURAS y PASADAS.
  - Cada tarjeta de cita muestra el lugar, fecha, hora, anotaciones y una sub-tarjeta con los datos del contacto asociado.
  - Cada cita tiene un menú (3 puntos) para Editar o Eliminar.

- **Vista de Contactos (pages/personas.dart)**:
  - Muestra una lista simple de todos los contactos registrados, cada uno con un ícono de persona, su nombre y teléfono.
  - Cada contacto tiene un menú (3 puntos) para Editar o Eliminar. Si se elimina un contacto, todas sus citas asociadas se borran automáticamente gracias al ON DELETE CASCADE de la base de datos que pusimos en clase.