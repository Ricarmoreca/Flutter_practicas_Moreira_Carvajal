import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  Future<void> _editTitle(BuildContext context, Task task) async {
    final formKey = GlobalKey<FormState>();
    var nuevoTitulo = task.title;
    String? errorMessage;
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Editar título'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Form(
                key: formKey,
                child: TextFormField(
                  initialValue: task.title,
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
              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorMessage!,
                    style: TextStyle(
                      color: Theme.of(dialogContext).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            Consumer<TasksViewModel>(
              builder: (context, viewModel, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: viewModel.isSaving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: viewModel.isSaving
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            formKey.currentState!.save();
                            try {
                              await viewModel.updateTask(
                                task.copyWith(title: nuevoTitulo),
                              );
                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext, true);
                              }
                            } on TaskFailure catch (failure) {
                              if (!dialogContext.mounted) return;
                              setDialogState(() {
                                errorMessage = failure.message;
                              });
                            } catch (error) {
                              debugPrint(
                                'Error inesperado al editar la tarea: $error',
                              );
                              if (!dialogContext.mounted) return;
                              setDialogState(() {
                                errorMessage =
                                    'No se pudo actualizar el título.';
                              });
                            }
                          },
                    child: viewModel.isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Título actualizado correctamente.')),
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
          Consumer<TasksViewModel>(
            builder: (context, viewModel, _) => FilledButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar'),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<TasksViewModel>().deleteTask(task.id);
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Tarea eliminada correctamente.')),
      );
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } catch (error) {
      debugPrint('Error inesperado al eliminar la tarea: $error');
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
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _editTitle(context, task),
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
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _deleteTask(context, task),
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
