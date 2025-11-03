import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'utils/app_router.dart';
import 'pages/splash_screen.dart';

// Clase para permitir conexiones SSL inseguras (necesario para desarrollo)
class DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Permitir conexiones SSL inseguras en desarrollo
  HttpOverrides.global = DevHttpOverrides();

  // Establecer orientación preferida
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Optimización: Reducir la carga de trabajo en el hilo principal
  // Esto ayuda a evitar el "Skipped frames" warning
  WidgetsFlutterBinding.ensureInitialized().scheduleWarmUpFrame();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp(
            title: 'Sistema de Tickets',
            debugShowCheckedModeBanner: false,
            navigatorKey: AppRouter.navigatorKey,
            theme: ThemeData(
              primarySwatch: Colors.green,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2D5F3F),
              ),
            ),
            onGenerateRoute: AppRouter.generateRoute,
            home: authProvider.isLoading
                ? const SplashScreen()
                : AppRouter.getHomeScreenForUserType(authProvider),
          );
        },
      ),
    );
  }
}
