import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'page/add_todo.dart';
import 'page/data_todo.dart';
import 'page/home_page.dart';
import 'page/login_page.dart';
import 'page/register_page.dart';
import 'page/update_todo.dart';
import 'page/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      initialRoute: 'welcome_screen',
      routes: {
        'welcome_screen': (context) => const WelcomeScreen(),
        'register_screen': (context) => const RegistrationScreen(),
        'login_screen': (context) => const LoginScreen(),
        'home_screen': (context) => const HomeScreen(),
        'data_todo': (context) => const DataMhs(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == 'add_todo') {
          return MaterialPageRoute<bool>(
            builder: (context) => const AddTodoScreen(),
          );
        }
        if (settings.name == 'update_todo') {
          final arguments = settings.arguments;
          if (arguments is Map<String, dynamic>) {
            return MaterialPageRoute<bool>(
              builder: (context) => UpdateTodoScreen(
                documentId: arguments['documentId'] as String,
                descTask: arguments['desc_task'] as String? ?? '',
                dateCreate: arguments['date_create'] as String? ?? '',
                dueDate: arguments['due_date'] as String? ?? '',
                priority: arguments['priority'] as String? ?? 'Medium',
              ),
            );
          }
        }
        return null;
      },
    );
  }
}
