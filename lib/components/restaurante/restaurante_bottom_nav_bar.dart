import 'package:flutter/material.dart';

class RestauranteBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final String nombreRestaurante;

  const RestauranteBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.nombreRestaurante,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      backgroundColor: const Color(0xFF1A47B8),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white.withOpacity(0.6),
      selectedFontSize: 12,
      unselectedFontSize: 12,
      onTap: (index) {
        if (index == currentIndex) return;

        switch (index) {
          case 0:
            Navigator.pushReplacementNamed(
              context,
              '/restaurante/home',
              arguments: {'nombreRestaurante': nombreRestaurante},
            );
            break;
          case 1:
            Navigator.pushReplacementNamed(
              context,
              '/restaurante/transacciones',
              arguments: {'nombreRestaurante': nombreRestaurante},
            );
            break;
          case 2:
            Navigator.pushReplacementNamed(
              context,
              '/restaurante/canjear',
              arguments: {'nombreRestaurante': nombreRestaurante},
            );
            break;
          // TEMPORALMENTE OCULTO - Descomentar después de la presentación
          // case 3:
          //   Navigator.pushReplacementNamed(
          //     context,
          //     '/restaurante/estadisticas',
          //     arguments: {'nombreRestaurante': nombreRestaurante},
          //   );
          //   break;
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Transacciones',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.qr_code_scanner),
          label: 'Canjear',
        ),
        // TEMPORALMENTE OCULTO - Descomentar después de la presentación
        // BottomNavigationBarItem(
        //   icon: Icon(Icons.bar_chart),
        //   label: 'Estadísticas',
        // ),
      ],
    );
  }
}
