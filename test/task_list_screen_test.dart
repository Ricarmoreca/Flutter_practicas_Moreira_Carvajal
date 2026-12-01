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
    final viewModel = TasksViewModel(_RetryingTaskRepository());
    await viewModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('El servidor tardó demasiado.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Producto recuperado'), findsOneWidget);
    expect(find.text('El servidor tardó demasiado.'), findsNothing);
  });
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
