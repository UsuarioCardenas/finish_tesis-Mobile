import 'dart:async';
import '../services/api_service.dart';
import '../utils/constants.dart';

/// Clase para gestionar la sesión del usuario y mantenerla activa
class SessionManager {
  final ApiService _apiService = ApiService();
  Timer? _heartbeatTimer;

  // Tiempo entre verificaciones del estado de la sesión (en minutos)
  static const int _heartbeatInterval = 5;

  /// Iniciar el heartbeat de la sesión
  void startSessionHeartbeat() {
    stopSessionHeartbeat(); // Asegurarse de que no hay timers activos

    _heartbeatTimer = Timer.periodic(
      Duration(minutes: _heartbeatInterval),
      (_) => _performHeartbeat(),
    );

    print('Session heartbeat iniciado');
  }

  /// Detener el heartbeat de la sesión
  void stopSessionHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    print('Session heartbeat detenido');
  }

  /// Realizar una petición al servidor para mantener la sesión activa
  Future<void> _performHeartbeat() async {
    // Si el timer ha sido cancelado, no continuamos
    if (_heartbeatTimer == null) {
      print('Timer cancelado, no se realiza heartbeat');
      return;
    }

    try {
      print('Realizando heartbeat de sesión...');
      // Usar el endpoint de perfil para verificar que la sesión sigue activa
      final response = await _apiService.get(Constants.perfilPoliciaEndpoint);

      if (response['success'] == true) {
        print('Heartbeat exitoso, sesión activa');
      } else {
        print('Heartbeat fallido: ${response['message']}');
        // No hacemos nada más, ApiService ya maneja la redirección a login si el token expiró
      }
    } catch (e) {
      print('Error en heartbeat: $e');
    }
  }

  /// Realizar un heartbeat inmediatamente
  Future<bool> performImmediateHeartbeat() async {
    try {
      final response = await _apiService.get(Constants.perfilPoliciaEndpoint);
      return response['success'] == true;
    } catch (e) {
      print('Error en heartbeat inmediato: $e');
      return false;
    }
  }

  // Patrón Singleton para tener una única instancia en toda la app
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();
}
