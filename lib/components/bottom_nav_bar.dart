import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final String? username;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    this.username,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    String route;
    Map<String, dynamic> args = {'username': username ?? 'Usuario'};

    switch (index) {
      case 0:
        route = '/home';
        break;
      case 1:
        route = '/tickets';
        break;
      case 2:
        route = '/use_ticket';
        // Si necesitas pasar argumentos específicos para este caso
        args.addAll({'date': null, 'code': null, 'value': null});
        break;
      case 3:
        route = '/history';
        break;
      default:
        return;
    }

    // Usar pushNamedAndRemoveUntil para limpiar el stack pero sin destruir el widget anterior
    Navigator.pushNamedAndRemoveUntil(
      context,
      route,
      (Route<dynamic> existingRoute) =>
          existingRoute.settings.name == route || existingRoute.isFirst,
      arguments: args,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2D5F3F),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        backgroundColor: Colors.white,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'Tickets',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: 'Usar'),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
        ],
        onTap: (index) => _onItemTapped(context, index),
      ),
    );
  }
}

// Pantalla placeholder para las secciones que aún no están implementadas
class PlaceholderPage extends StatelessWidget {
  final String title;
  final String? username;

  const PlaceholderPage({super.key, required this.title, this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5F3F),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Pantalla de $title',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Próximamente',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: title == 'Más' ? 2 : 3,
        username: username,
      ),
    );
  }
}
