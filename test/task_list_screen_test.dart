import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  testWidgets('shows the specific error and retries successfully', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final viewModel = TasksViewModel(_RetryingTaskRepository());
    await viewModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const TaskListScreen(),
        ),
      ),
    );

    expect(find.text('Inventario de productos'), findsOneWidget);
    expect(find.byTooltip('Actualizar tareas'), findsOneWidget);
    expect(find.byTooltip('Configuración'), findsOneWidget);
    expect(find.text('El servidor tardó demasiado.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    _expectCenterOnScreen(tester, find.text('Inventario de productos'));
    _expectCenterOnScreen(tester, find.byTooltip('Actualizar tareas'));
    _expectCenterOnScreen(tester, find.byTooltip('Configuración'));
    _expectCenterOnScreen(tester, find.text('El servidor tardó demasiado.'));
    _expectCenterOnScreen(tester, find.text('Reintentar'));

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Producto recuperado'), findsOneWidget);
    expect(find.text('Buscar por título'), findsOneWidget);
    expect(find.text('Solo pendientes'), findsOneWidget);
    expect(find.text('Limpiar filtros'), findsOneWidget);
    expect(find.text('El servidor tardó demasiado.'), findsNothing);
    _expectCenterOnScreen(tester, find.text('Producto recuperado'));
    _expectCenterOnScreen(tester, find.text('Buscar por título'));
    _expectCenterOnScreen(tester, find.text('Solo pendientes'));
    _expectCenterOnScreen(tester, find.text('Limpiar filtros'));
    expect(tester.takeException(), isNull);
  });
}

void _expectCenterOnScreen(WidgetTester tester, Finder finder) {
  final center = tester.getCenter(finder);
  expect(center.dx, inInclusiveRange(0, 360));
  expect(center.dy, inInclusiveRange(0, 800));
}

class _RetryingTaskRepository implements TaskRepository {
  var _attempts = 0;

  @override
  Future<List<Task>> getTasks() async {
    _attempts++;
    if (_attempts == 1) {
      throw const TaskFailure('El servidor tardó demasiado.');
    }
    return [
      const Task(
        id: 1,
        title: 'Producto recuperado',
        description: 'Detalle',
        priority: 'Media',
        isCompleted: false,
        userId: 1,
      ),
    ];
  }

  @override
  void save(Task task) {}

  @override
  Future<Task> createTask(String title, String description, String priority) =>
      throw UnimplementedError();

  @override
  Future<void> updateTask(Task task) => throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) => throw UnimplementedError();
}
