import 'package:equatable/equatable.dart';
import '../../models/task.dart';
import 'task_event.dart';

// STATES = what the UI should currently look like.
// The Bloc's job is: take an Event in, decide the new State, emit it.
// The UI only ever reacts to States — it never mutates data itself.
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

// Shown briefly while tasks are first loading from Hive.
class TaskLoading extends TaskState {}

// The main "loaded" state — holds the full list plus the currently
// selected filter. The UI derives what to display from these two.
class TaskLoaded extends TaskState {
  final List<Task> allTasks;
  final TaskFilter filter;

  const TaskLoaded({required this.allTasks, this.filter = TaskFilter.all});

  // Computed getter — the UI asks for `visibleTasks`, and this
  // decides what that means based on the current filter.
  List<Task> get visibleTasks {
    switch (filter) {
      case TaskFilter.active:
        return allTasks.where((t) => !t.isDone).toList();
      case TaskFilter.completed:
        return allTasks.where((t) => t.isDone).toList();
      case TaskFilter.all:
        return allTasks;
    }
  }

  TaskLoaded copyWith({List<Task>? allTasks, TaskFilter? filter}) {
    return TaskLoaded(
      allTasks: allTasks ?? this.allTasks,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [allTasks, filter];
}
