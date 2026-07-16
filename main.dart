import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'blocs/task/task_bloc.dart';
import 'blocs/task/task_event.dart';
import 'services/task_service.dart';
import 'screens/task_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(TaskService.boxName);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocProvider creates the TaskBloc and makes it available to
    // every widget below it. We immediately dispatch LoadTasks so
    // the app loads saved data on startup.
    return BlocProvider(
      create: (_) => TaskBloc()..add(LoadTasks()),
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          useMaterial3: true,
        ),
        home: const TaskListScreen(),
      ),
    );
  }
}
