import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  testWidgets('shows tasks and updates completion status', (
    WidgetTester tester,
  ) async {
    final viewModel = TasksViewModel(LocalTaskRepository());
    await viewModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: const TaskFlowApp(),
      ),
    );

    expect(find.text('Yogurt de durazno'), findsOneWidget);
    expect(find.text('Comida de gato'), findsOneWidget);
    expect(find.text('Papel higienico'), findsOneWidget);

    await tester.tap(find.text('Yogurt de durazno'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: agotado'), findsOneWidget);

    await tester.tap(find.text('Marcar como en stock'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: en stock'), findsOneWidget);
    expect(find.text('Marcar como agotado'), findsOneWidget);
    expect(
      find.text('Producto actualizado: ahora está en stock.'),
      findsOneWidget,
    );
  });
}
