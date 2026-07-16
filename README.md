# Task Manager — Flutter (BLoC)

A simple offline task manager built with Flutter, using the **BLoC pattern**
for state management. Add, complete, delete, and filter tasks — all
persisted locally on the device.

## Features
- Create, complete (toggle), and delete tasks
- Filter tasks: All / Active / Completed
- Local persistence using **Hive** (fully offline)
- State management using **flutter_bloc** (Events -> Bloc -> States)
- Swipe-to-delete

## Tech Stack
- Flutter & Dart
- flutter_bloc + equatable
- Hive (local NoSQL storage)
- uuid

## Architecture

```
lib/
  models/          -> Task class (plain data model)
  services/         -> TaskService (talks directly to Hive)
  blocs/task/         -> task_event.dart, task_state.dart, task_bloc.dart
  screens/               -> TaskListScreen (UI)
  widgets/                -> TaskTile (reusable UI component)
  main.dart                 -> app entry point, Hive + BlocProvider setup
```

## How the BLoC pattern works here

```
UI  --(dispatches Event, e.g. AddTaskEvent)-->  TaskBloc
TaskBloc --(calls)-->  TaskService (Hive)
TaskBloc --(emits new State, e.g. TaskLoaded)-->  UI rebuilds
```

- **Events** (`task_event.dart`) describe things that happened —
  `LoadTasks`, `AddTaskEvent`, `ToggleTaskEvent`, `DeleteTaskEvent`,
  `FilterTasksEvent`.
- **States** (`task_state.dart`) describe what the UI should show —
  `TaskLoading` or `TaskLoaded` (which holds the task list + active filter).
- **TaskBloc** (`task_bloc.dart`) is the only piece that turns an Event
  into a new State. The UI never changes data directly — it only ever
  dispatches events via `context.read<TaskBloc>().add(...)`.
- `BlocBuilder<TaskBloc, TaskState>` in the UI rebuilds automatically
  whenever a new state is emitted.

This is deliberately the same underlying app shape (CRUD + local storage)
as my other project, [notes_app](../notes_app), but using **BLoC** instead
of **Provider** — to demonstrate both state management approaches.

## Getting Started
1. Clone the repo
2. Run `flutter pub get`
3. Run `flutter run`

## Possible Improvements
- Due dates / reminders
- Task categories
- Cloud sync
- Dark mode
