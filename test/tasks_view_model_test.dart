import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('crear, editar y eliminar actualizan la lista', () async {
    final model = TasksViewModel(
      FakeTaskRepository([_task(1, 'Tarea original')]),
    );
    await model.loadTasks();

    await model.createTask('Tarea nueva', 'Descripción', 'Alta');
    expect(model.tasks, hasLength(2));
    expect(model.tasks.last.title, 'Tarea nueva');
    expect(model.tasks.last.description, 'Descripción');
    expect(model.tasks.last.priority, 'Alta');

    final edited = model.tasks.first.copyWith(title: 'Tarea editada');
    await model.updateTask(edited);
    expect(model.findTask(1)?.title, 'Tarea editada');

    await model.deleteTask(model.tasks.last.id);
    expect(model.tasks, hasLength(1));
    expect(model.findTask(1)?.title, 'Tarea editada');
  });
}

Task _task(int id, String title) => Task(
  id: id,
  title: title,
  description: 'Descripción',
  priority: 'Media',
  isCompleted: false,
  userId: 1,
);
