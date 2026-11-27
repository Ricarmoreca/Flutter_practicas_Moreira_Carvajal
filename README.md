# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Alcance de TaskFlow

Problema: Necesito organizar inventario de productos para no haber margen de error.
Usuario objetivo: Empleado de supermercado que verifica productos.

### Historias de usuario y criterios de aceptación
1. Como empleado, quiero listar los productos que hay dentro de la aplicación.
   Criterio: la lista muestra título, prioridad y estado de cada producto.
2. Como empleado, quiero abrir un producto para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle del producto elegido.
3. Como empleado, quiero agregar más productos para registrar mercadería nueva.
   Criterio: el formulario guarda un producto válido y la lista lo muestra.
4. Como empleado, quiero editar un producto para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como empleado, quiero eliminar un producto que no volverá a restock para limpiar la lista.
   Criterio: después de confirmar, el producto desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (en stock/agotado),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /products          listar productos
GET /products/:id      consultar detalle
POST /products         agregar producto
PATCH /products/:id    actualizar producto
DELETE /products/:id   eliminar producto

Estas rutas describen el contrato pendiente para productos; no corresponden a
la API de tareas conectada actualmente.

## API de tareas

TaskFlow consulta tareas de JSONPlaceholder mediante una petición `GET` a:

`https://jsonplaceholder.typicode.com/todos?userId=1`

El parámetro de consulta `userId` filtra las tareas del usuario. TaskFlow usa
el valor `1` en `TaskApiService`.

Cada objeto recibido incluye los campos `userId`, `id`, `title` y `completed`.
`Task.fromJson` asigna esos campos al modelo (`completed` se convierte en
`isCompleted`) y completa los campos que la API no envía con estos valores:

- `description`: `Sin descripción (API)`
- `priority`: `Sin prioridad (API)`

### Escrituras y flujo CRUD

TaskFlow implementa las operaciones remotas sobre `/todos`:

- Crear: `POST /todos` envía un mapa JSON con título, descripción, prioridad,
  estado inicial y `userId`.
- Editar: `PATCH /todos/:id` envía los campos de la tarea, incluido el título
  actualizado.
- Eliminar: `DELETE /todos/:id` se ejecuta únicamente después de confirmar el
  diálogo.

JSONPlaceholder simula las escrituras: responde a POST, PATCH y DELETE, pero no
las persiste en el servidor. La aplicación refleja la respuesta en la lista
durante la sesión; al volver a cargar, GET devuelve los datos originales del
servidor. Por tanto, las tareas creadas pueden desaparecer, las editadas pueden
recuperar su título anterior y las eliminadas pueden volver a aparecer.

Las operaciones solo actualizan el estado local después de que la petición
remota termine correctamente. Si falla, la pantalla muestra un `SnackBar` y
mantiene la lista sin aplicar ese cambio.

### Evidencia de crear, editar y eliminar

Toma las capturas manualmente con la herramienta Recortes de Windows
(`Win` + `Shift` + `S`) mientras ejecutas la aplicación:

1. **Crear:** captura la lista antes; abre "Nueva tarea", completa y guarda;
   captura la lista después junto al mensaje "Tarea creada".
2. **Editar:** captura el detalle con el título original; edítalo y guarda;
   captura el título actualizado y el `SnackBar` de éxito.
3. **Eliminar:** captura el detalle antes; pulsa "Eliminar tarea" y captura el
   diálogo de confirmación; confirma y captura la lista después, sin esa tarea.

Las capturas muestran el resultado durante esa sesión; al recargar, JSONPlaceholder
puede devolver el conjunto de datos original porque sus escrituras son simuladas.

## Cómo provocar los estados de la interfaz

### Carga

Al iniciar la aplicación se ejecuta `loadTasks()` y se muestran un indicador
circular y el texto "Cargando el inventario...".

- Para verlo de nuevo, pulsa el botón de actualización de la barra superior.
- También se puede activar al usar el gesto de deslizar hacia abajo sobre la
  lista.
- Mientras dura la carga, el botón de actualización permanece deshabilitado y
  no se pueden iniciar nuevas cargas simultáneamente.

### Éxito

Cuando la petición remota responde correctamente, la lista conserva los
productos recibidos de JSONPlaceholder.

- Abre un producto desde la lista.
- Pulsa "Marcar como en stock" o "Marcar como agotado".
- Aparece un mensaje `SnackBar` con el texto "Producto actualizado: ahora está
  en stock." o "Producto actualizado: ahora está agotado.".
- El estado cambia inmediatamente en la lista y en el detalle; la modificación
  permanece solo en memoria y se pierde al volver a cargar desde la API.

### Vacío

El estado vacío se muestra si `getTasks()` finaliza con una lista sin
productos y no existe ningún mensaje de error.

- En la configuración actual de la API no es habitual que ocurra, porque
  JSONPlaceholder devuelve productos para `userId = 1`.
- Para probarlo, sustituye temporalmente `RemoteTaskRepository` por un
  repositorio que devuelva `List.empty()` o modifica el resultado de prueba
  en `TasksViewModel.loadTasks()`.
- La pantalla mostrará "No hay productos disponibles" junto al botón
  "Actualizar inventario".

### Error

El estado de error se activa cuando `TaskApiService.getTasks()` lanza una
excepción.

- Desactiva temporalmente la conexión a internet o deshabilita el acceso a
  `jsonplaceholder.typicode.com` y inicia o actualiza la aplicación.
- También puede interceptarse la petición con la herramienta de red del
  navegador o usar un valor de red que provoque un fallo.
- La pantalla muestra "No se pudo cargar el inventario", una descripción del
  problema y el botón "Reintentar".
- El botón ejecuta de nuevo `loadTasks()` y vuelve a consultar la API.

### Detalle inexistente

- Si se abre una ruta `/task/:id` cuyo identificador no existe en la lista
  cargada, el detalle muestra "No se encontró este producto en el inventario.".
- Esto evita mostrar una pantalla en blanco y conserva la posibilidad de volver
  a la lista mediante la navegación superior.