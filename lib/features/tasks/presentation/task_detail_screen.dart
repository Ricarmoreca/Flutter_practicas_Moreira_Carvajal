import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  Future<String?> _requestTitle(BuildContext context, String currentTitle) {
    final formKey = GlobalKey<FormState>();
    var nuevoTitulo = currentTitle;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar título'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: currentTitle,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (value) {
              final title = value?.trim() ?? '';
              if (title.isEmpty) return 'Escribe un título.';
              if (title.length < 3) return 'Usa al menos 3 caracteres.';
              return null;
            },
            onSaved: (value) => nuevoTitulo = value!.trim(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              formKey.currentState!.save();
              Navigator.pop(dialogContext, nuevoTitulo);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _editTitle(BuildContext context, Task task) async {
    final nuevoTitulo = await _requestTitle(context, task.title);
    if (nuevoTitulo == null || !context.mounted) return;

    try {
      await context.read<TasksViewModel>().updateTask(
        task.copyWith(title: nuevoTitulo),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Título actualizado correctamente.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar el título.')),
      );
    }
  }

  Future<void> _deleteTask(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Eliminar ${task.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<TasksViewModel>().deleteTask(task.id);
      if (context.mounted) context.pop();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar la tarea')),
        );
      }
    }
  }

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
                ElevatedButton(
                  onPressed: () => _editTitle(context, task),
                  child: const Text('Editar título'),
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _deleteTask(context, task),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar tarea'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
    );
  }
}
