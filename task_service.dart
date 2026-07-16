import 'package:hive/hive.dart';
import '../models/task.dart';

// Data layer — the only file that touches Hive directly.
// Identical role to NoteService in the other project: it isolates
// "how we store things" from "how the app behaves".
class TaskService {
  static const String boxName = 'tasksBox';

  Box get _box => Hive.box(boxName);

  List<Task> getAllTasks() {
    return _box.values
        .map((item) => Task.fromMap(Map<dynamic, dynamic>.from(item)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveTask(Task task) async {
    await _box.put(task.id, task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }
}
