import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/bindings/initial_binding.dart';
import 'app/data/repositories/hybrid_repository.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    HybridContactRepository.useFirebase = true;
    debugPrint(
      "Firebase initialized successfully. Operating in Online sync mode.",
    );
  } catch (e) {
    HybridContactRepository.useFirebase = false;
    debugPrint(
      "Firebase initialization failed/skipped: $e. Operating in Offline SQLite mode.",
    );
  }

  // Inject all dependencies at the initial stage
  InitialBinding().dependencies();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Houzeo Contacts',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
