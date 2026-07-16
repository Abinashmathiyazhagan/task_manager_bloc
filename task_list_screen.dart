import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/task/task_bloc.dart';
import '../blocs/task/task_event.dart';
import '../blocs/task/task_state.dart';
import '../widgets/task_tile.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  void _showAddTaskDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'What needs doing?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                // context.read<TaskBloc>() grabs the Bloc instance
                // without listening for rebuilds — we're just
                // dispatching an event here, not reading state.
                context.read<TaskBloc>().add(AddTaskEvent(title));
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      body: Column(
        children: [
          _FilterChips(),
          Expanded(
            // BlocBuilder listens to TaskBloc and rebuilds this
            // widget every time a new State is emitted.
            child: BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                if (state is TaskLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is TaskLoaded) {
                  final tasks = state.visibleTasks;

                  if (tasks.isEmpty) {
                    return const Center(child: Text('No tasks here.'));
                  }

                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskTile(
                        task: task,
                        onToggle: () => context
                            .read<TaskBloc>()
                            .add(ToggleTaskEvent(task.id)),
                        onDelete: () => context
                            .read<TaskBloc>()
                            .add(DeleteTaskEvent(task.id)),
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Small internal widget for the All / Active / Completed filter chips.
class _FilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final currentFilter =
            state is TaskLoaded ? state.filter : TaskFilter.all;

        Widget chip(String label, TaskFilter filter) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(label),
              selected: currentFilter == filter,
              onSelected: (_) =>
                  context.read<TaskBloc>().add(FilterTasksEvent(filter)),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              chip('All', TaskFilter.all),
              chip('Active', TaskFilter.active),
              chip('Completed', TaskFilter.completed),
            ],
          ),
        );
      },
    );
  }
}
