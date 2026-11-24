import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    if (viewModel.successMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.successMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );
        viewModel.clearSuccessMessage();
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de producto')),
      body: task == null
          ? const Center(
              child: Text('No se encontró este producto en el inventario.'),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Text('Prioridad: ${task.priority}'),
                Text(task.isCompleted ? 'Estado: en stock' : 'Estado: agotado'),
                Text('Usuario: ${task.userId}'),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    context.read<TasksViewModel>().toggleCompleted(task.id);
                  },
                  icon: Icon(
                    task.isCompleted
                        ? Icons.remove_shopping_cart
                        : Icons.add_shopping_cart,
                  ),
                  label: Text(
                    task.isCompleted
                        ? 'Marcar como agotado'
                        : 'Marcar como en stock',
                  ),
                ),
              ],
            ),
    );
  }
}
