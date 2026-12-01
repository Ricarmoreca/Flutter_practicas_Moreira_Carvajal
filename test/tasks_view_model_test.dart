import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  test('loadTasks exposes TaskFailure and always clears loading', () async {
    final repository = _ControlledTaskRepository(
      loadError: const TaskFailure('No hay conexión.'),
    );
    final viewModel = TasksViewModel(repository);

    await viewModel.loadTasks();

    expect(viewModel.errorMessage, 'No hay conexión.');
    expect(viewModel.isLoading, isFalse);
  });

  test('tracks saving while creating, updating, and deleting', () async {
    final repository = _ControlledTaskRepository(tasks: [_task(1)]);
    final viewModel = TasksViewModel(repository);
    await viewModel.loadTasks();

    final createOperation = viewModel.createTask('Nuevo', 'Detalle', 'Media');
    expect(viewModel.isSaving, isTrue);
    await expectLater(
      viewModel.createTask('Duplicado', 'Detalle', 'Media'),
      throwsA(isA<TaskFailure>()),
    );
    repository.createCompleter.complete(_task(2));
    await createOperation;
    expect(viewModel.isSaving, isFalse);

    final updateOperation = viewModel.updateTask(
      _task(1).copyWith(title: 'Editado'),
    );
    expect(viewModel.isSaving, isTrue);
    repository.updateCompleter.complete();
    await updateOperation;
    expect(viewModel.isSaving, isFalse);

    final deleteOperation = viewModel.deleteTask(1);
    expect(viewModel.isSaving, isTrue);
    repository.deleteCompleter.complete();
    await deleteOperation;
    expect(viewModel.isSaving, isFalse);
  });
}

Task _task(int id) => Task(
  id: id,
  title: 'Tarea $id',
  description: 'Detalle',
  priority: 'Media',
  isCompleted: false,
  userId: 1,
);

class _ControlledTaskRepository implements TaskRepository {
  _ControlledTaskRepository({this.tasks = const [], this.loadError});

  final List<Task> tasks;
  final Object? loadError;
  final createCompleter = Completer<Task>();
  final updateCompleter = Completer<void>();
  final deleteCompleter = Completer<void>();

  @override
  Future<List<Task>> getTasks() async {
    if (loadError != null) throw loadError!;
    return tasks;
  }

  @override
  void save(Task task) {}

  @override
  Future<Task> createTask(String title, String description, String priority) =>
      createCompleter.future;

  @override
  Future<void> updateTask(Task task) => updateCompleter.future;

  @override
  Future<void> deleteTask(int id) => deleteCompleter.future;
}
