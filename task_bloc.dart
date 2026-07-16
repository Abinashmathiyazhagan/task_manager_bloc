import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import 'task_event.dart';
import 'task_state.dart';

// The BLoC itself. Think of it as a translator sitting between
// the UI and the data layer:
//
//   UI  --(adds Event)-->  Bloc  --(calls)-->  TaskService (Hive)
//   UI  <--(emits State)-- Bloc
//
// For every event type we register a handler with `on<EventType>`.
// Inside each handler we do the work, then call emit() with the
// new state. flutter_bloc automatically rebuilds any widget
// listening to this Bloc whenever a new state is emitted.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskService _service = TaskService();
  final _uuid = const Uuid();

  TaskBloc() : super(TaskLoading()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTaskEvent>(_onAddTask);
    on<ToggleTaskEvent>(_onToggleTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<FilterTasksEvent>(_onFilterTasks);
  }

  void _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) {
    final tasks = _service.getAllTasks();
    emit(TaskLoaded(allTasks: tasks));
  }

  Future<void> _onAddTask(AddTaskEvent event, Emitter<TaskState> emit) async {
    final current = state;
    if (current is! TaskLoaded) return;

    final newTask = Task(
      id: _uuid.v4(),
      title: event.title,
      createdAt: DateTime.now(),
    );
    await _service.saveTask(newTask);

    // Build the new list and emit a new state — we never mutate
    // the old list in place, we always create a fresh one.
    final updatedTasks = [newTask, ...current.allTasks];
    emit(current.copyWith(allTasks: updatedTasks));
  }

  Future<void> _onToggleTask(
    ToggleTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    final current = state;
    if (current is! TaskLoaded) return;

    final updatedTasks = current.allTasks.map((task) {
      if (task.id == event.taskId) {
        final toggled = task.copyWith(isDone: !task.isDone);
        _service.saveTask(toggled); // persist the change
        return toggled;
      }
      return task;
    }).toList();

    emit(current.copyWith(allTasks: updatedTasks));
  }

  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    final current = state;
    if (current is! TaskLoaded) return;

    await _service.deleteTask(event.taskId);
    final updatedTasks =
        current.allTasks.where((t) => t.id != event.taskId).toList();
    emit(current.copyWith(allTasks: updatedTasks));
  }

  void _onFilterTasks(FilterTasksEvent event, Emitter<TaskState> emit) {
    final current = state;
    if (current is! TaskLoaded) return;
    emit(current.copyWith(filter: event.filter));
  }
}
