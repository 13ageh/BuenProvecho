import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth/login_screen.dart';
import 'package:flutter_application_1/screens/navigation/main_navigation.dart';
import 'package:flutter_application_1/services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await ApiService.getToken();
  runApp(MyApp(conSesion: token != null));
}

class MyApp extends StatelessWidget {
  final bool conSesion;

  const MyApp({super.key, this.conSesion = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BuenProvecho',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1B5E57),
      ),
      home: conSesion ? const MainNavigation() : const LoginScreen(),
    );
  }
}
