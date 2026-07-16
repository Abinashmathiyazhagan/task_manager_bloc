import 'package:equatable/equatable.dart';

// EVENTS = things that HAPPEN (usually triggered by user actions).
// The UI never changes state directly — it only ever "adds an event"
// to the Bloc. The Bloc decides what to do about it.
//
// Equatable lets us compare two events/states for equality based on
// their properties (instead of reference identity) — this matters
// because Bloc/flutter_bloc uses equality checks to decide whether
// to rebuild the UI.
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

// Fired once when the app starts, to load saved tasks from disk.
class LoadTasks extends TaskEvent {}

// Fired when the user submits the "add task" form.
class AddTaskEvent extends TaskEvent {
  final String title;
  const AddTaskEvent(this.title);

  @override
  List<Object?> get props => [title];
}

// Fired when the user taps the checkbox on a task.
class ToggleTaskEvent extends TaskEvent {
  final String taskId;
  const ToggleTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

// Fired when the user swipes/deletes a task.
class DeleteTaskEvent extends TaskEvent {
  final String taskId;
  const DeleteTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

// Fired when the user taps a filter chip (All / Active / Completed).
enum TaskFilter { all, active, completed }

class FilterTasksEvent extends TaskEvent {
  final TaskFilter filter;
  const FilterTasksEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
