import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import '../pages/home_page.dart';
import '../pages/login_page.dart';
import '../pages/tickets_page.dart';
import '../pages/history_page.dart';
import '../pages/use_ticket_page.dart';

// Importamos las páginas de restaurante
import '../pages/restaurante/home_restaurante_page.dart';
import '../pages/restaurante/perfil_restaurante_page.dart';
import '../pages/restaurante/estadisticas_page.dart';
import '../pages/restaurante/transacciones_page.dart';
import '../pages/restaurante/validar_codigo_page.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Extraer argumentos
    final args = settings.arguments as Map<String, dynamic>?;

    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginPage());

      // Rutas para usuarios estándar
      case '/home':
        return MaterialPageRoute(
          builder: (_) => HomePage(username: args?['username'] ?? 'Usuario'),
        );

      case '/tickets':
        return MaterialPageRoute(
          builder: (_) => TicketsPage(username: args?['username'] ?? 'Usuario'),
        );

      case '/history':
        return MaterialPageRoute(
          builder: (_) => HistoryPage(username: args?['username'] ?? 'Usuario'),
        );

      case '/use_ticket':
        return MaterialPageRoute(
          builder: (_) => UseTicketPage(
            username: args?['username'] ?? 'Usuario',
            date: args?['date'],
            code: args?['code'],
            value: args?['value'],
          ),
        );

      // Rutas para restaurantes
      case '/restaurante/home':
        return MaterialPageRoute(
          builder: (_) => RestauranteHomePage(
            nombreRestaurante: args?['nombreRestaurante'] ?? 'Restaurante',
          ),
        );

      case '/restaurante/perfil':
        return MaterialPageRoute(
          builder: (_) => PerfilRestaurantePage(
            nombreRestaurante: args?['nombreRestaurante'] ?? 'Restaurante',
          ),
        );

      case '/restaurante/estadisticas':
        return MaterialPageRoute(
          builder: (_) => EstadisticasPage(
            nombreRestaurante: args?['nombreRestaurante'] ?? 'Restaurante',
          ),
        );

      case '/restaurante/transacciones':
        return MaterialPageRoute(
          builder: (_) => TransaccionesPage(
            nombreRestaurante: args?['nombreRestaurante'] ?? 'Restaurante',
          ),
        );

      case '/restaurante/canjear':
        return MaterialPageRoute(
          builder: (_) => ValidarCodigoPage(
            nombreRestaurante: args?['nombreRestaurante'] ?? 'Restaurante',
          ),
        );

      case '/restaurante/validar-codigo':
        return MaterialPageRoute(
          builder: (_) => ValidarCodigoPage(
            nombreRestaurante: args?['nombreRestaurante'] ?? 'Restaurante',
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  static Widget getHomeScreenForUserType(AuthProvider authProvider) {
    if (!authProvider.isAuthenticated) {
      return const LoginPage();
    }

    // Decidir qué pantalla mostrar según el tipo de usuario
    if (authProvider.isPolicia()) {
      return HomePage(username: 'Policía');
    } else if (authProvider.isRestaurante()) {
      // Para restaurantes, redireccionar a la pantalla de inicio de restaurantes
      Navigator.of(navigatorKey.currentContext!).pushReplacementNamed(
        '/restaurante/home',
        arguments: {'nombreRestaurante': 'Restaurante'},
      );
      // Mientras se navega, mostrar un indicador de carga
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else {
      return HomePage(username: 'Usuario');
    }
  }

  // Clave para acceder al NavigatorState desde métodos estáticos
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
}
