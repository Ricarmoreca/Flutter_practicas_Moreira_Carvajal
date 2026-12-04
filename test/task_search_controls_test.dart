import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('combines search and pending filter and clears them accessibly', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();

    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final viewModel = TasksViewModel(
      FakeTaskRepository([
        _task(1, 'Arroz', isCompleted: false),
        _task(2, 'Arroz integral', isCompleted: true),
        _task(3, 'Frijoles', isCompleted: false),
      ]),
    );
    await viewModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.bySemanticsLabel('Buscar por título'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(SwitchListTile)).label,
      'Solo pendientes',
    );
    expect(
      tester.getSemantics(find.byType(TextButton)).label,
      'Limpiar filtros',
    );

    await tester.enterText(find.byType(TextField), 'arroz');
    await tester.pumpAndSettle();
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Arroz integral'), findsOneWidget);
    expect(find.text('Frijoles'), findsNothing);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Arroz integral'), findsNothing);

    await tester.enterText(find.byType(TextField), 'sin coincidencias');
    await tester.pumpAndSettle();
    expect(find.text('No hay resultados para estos filtros.'), findsOneWidget);

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.text('No hay resultados para estos filtros.'), findsNothing);
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Arroz integral'), findsOneWidget);
    expect(find.text('Frijoles'), findsOneWidget);
    expect(viewModel.onlyPending, isFalse);
    expect(viewModel.query, isEmpty);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}

Task _task(int id, String title, {required bool isCompleted}) => Task(
  id: id,
  title: title,
  description: 'Descripción',
  priority: 'Media',
  isCompleted: isCompleted,
  userId: 1,
);
