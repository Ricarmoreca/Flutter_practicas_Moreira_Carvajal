import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_detail_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );
    await tester.tap(find.text('Guardar producto'));
    await tester.pump();
    expect(find.text('Escribe el nombre del producto.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.text('No hay productos disponibles'), findsOneWidget);
  });

  testWidgets('crear desde el formulario muestra el resultado en la lista', (
    tester,
  ) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/new',
          builder: (context, state) => const TaskFormScreen(),
        ),
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Arroz');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Arroz de grano largo',
    );
    await tester.tap(find.text('Guardar producto'));
    await tester.pumpAndSettle();

    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Tarea creada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('crear muestra el error de la API', (tester) async {
    final model = TasksViewModel(_FailingTaskRepository([], 'create'));
    await model.loadTasks();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/new',
          builder: (context, state) => const TaskFormScreen(),
        ),
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Arroz');
    await tester.enterText(find.byType(TextFormField).at(1), 'Descripción');
    await tester.tap(find.text('Guardar producto'));
    await tester.pumpAndSettle();

    expect(find.text('Error de prueba.'), findsOneWidget);
    expect(find.text('Nuevo producto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editar desde el detalle muestra el título actualizado', (
    tester,
  ) async {
    final model = TasksViewModel(FakeTaskRepository([_task()]));
    await model.loadTasks();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/task/:id',
          builder: (context, state) =>
              TaskDetailScreen(taskId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/task/1');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar título'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Producto editado');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Producto editado'), findsOneWidget);
    expect(find.text('Título actualizado correctamente.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editar muestra el error de la API y conserva el detalle', (
    tester,
  ) async {
    final model = TasksViewModel(_FailingTaskRepository([_task()], 'update'));
    await model.loadTasks();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/task/:id',
          builder: (context, state) =>
              TaskDetailScreen(taskId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/task/1');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar título'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Producto editado');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Error de prueba.'), findsOneWidget);
    expect(find.text('Producto de prueba'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('eliminar confirma el éxito y vuelve a la lista', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([_task()]));
    await model.loadTasks();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/task/:id',
          builder: (context, state) =>
              TaskDetailScreen(taskId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/task/1');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Tarea eliminada correctamente.'), findsOneWidget);
    expect(find.text('No hay productos disponibles'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('eliminar muestra el error y conserva el detalle', (
    tester,
  ) async {
    final model = TasksViewModel(_FailingTaskRepository([_task()], 'delete'));
    await model.loadTasks();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/task/:id',
          builder: (context, state) =>
              TaskDetailScreen(taskId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/task/1');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Error de prueba.'), findsOneWidget);
    expect(find.text('Producto de prueba'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Task _task() => const Task(
  id: 1,
  title: 'Producto de prueba',
  description: 'Descripción',
  priority: 'Media',
  isCompleted: false,
  userId: 1,
);

class _FailingTaskRepository extends FakeTaskRepository {
  _FailingTaskRepository(super.items, this.operation);

  final String operation;

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (operation == 'create') throw const TaskFailure('Error de prueba.');
    return super.createTask(title, description, priority);
  }

  @override
  Future<void> updateTask(Task task) async {
    if (operation == 'update') throw const TaskFailure('Error de prueba.');
    return super.updateTask(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (operation == 'delete') throw const TaskFailure('Error de prueba.');
    return super.deleteTask(id);
  }
}
