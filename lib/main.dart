import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get_storage/get_storage.dart';

import 'core/app_binding.dart';
import 'core/app_routes.dart';
import 'firebase_options.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();
  // Register theme controller early so theme preference is applied before building the app
  Get.put(ThemeController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4CAF50),
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      useMaterial3: true,
    );

    final darkTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4CAF50),
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData(brightness: Brightness.dark).textTheme),
      useMaterial3: true,
    );

    return GetX<ThemeController>(
      builder: (tc) {
        return GetMaterialApp(
          title: 'Tutor Booking',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: tc.themeMode.value,
          initialBinding: AppBinding(),
          initialRoute: AppRoutes.login,
          getPages: AppRoutes.pages,
          builder: (context, child) {
            // Wrap with auth listener for auto-routing if needed
            Get.find<AuthController>();
            return child!;
          },
        );
      },
    );
  }
}
