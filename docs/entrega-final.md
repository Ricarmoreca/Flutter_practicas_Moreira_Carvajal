# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/Ricarmoreca/Flutter_practicas_Moreira_Carvajal
- APK: APK release adjunto junto con esta entrega. Ubicación: `build/app/outputs/flutter-apk/app-release.apk`.
- Problema que resuelve: TaskFlow permite consultar, crear, editar y eliminar tareas del inventario desde una aplicación móvil. También facilita buscar tareas y conocer cuáles están pendientes.
- Usuario objetivo: empleados que necesitan organizar y consultar el inventario de productos.
- Historial: el repositorio muestra al menos 16 commits visibles en el servidor.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/01-lista.png)
![Detalle de una tarea](capturas/02-detalle.png)
![Formulario y validación](capturas/03-formulario.png)
![Error recuperable y Reintentar](capturas/04-error.png)

- La primera captura muestra la lista de tareas obtenida desde la API, incluyendo título, prioridad y estado.
- La segunda captura muestra el detalle de una tarea seleccionada, con su descripción, prioridad y estado.
- La tercera captura muestra el formulario para crear una tarea y la validación aplicada a sus campos.
- La cuarta captura muestra el mensaje de error producido cuando no se puede cargar la información y el botón Reintentar.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API y endpoint utilizado: `https://jsonplaceholder.typicode.com`; utiliza `GET /todos?userId=1`, `POST /todos`, `PATCH /todos/:id` y `DELETE /todos/:id`.
- Flujo comprobado: la aplicación carga la lista de tareas, permite abrir el detalle de una tarea y ejecutar operaciones de creación, edición y eliminación.
- Pruebas: `flutter analyze` terminó sin errores y `flutter test` aprobó las 16 pruebas.
- Limitación conocida: JSONPlaceholder simula las operaciones de escritura, por lo que los cambios creados, editados o eliminados no se almacenan permanentemente y pueden desaparecer al volver a cargar la lista.