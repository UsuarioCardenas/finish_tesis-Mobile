class Constants {
  // API URLs
  // 10.0.2.2 es la IP especial que el emulador de Android usa para acceder al localhost de la máquina host
  static const String apiBaseUrl = 'https://10.0.2.2:7030';
  static const String loginEndpoint = '$apiBaseUrl/api/Account/login-mobile';

  // API Endpoints para Policía
  static const String perfilPoliciaEndpoint =
      '$apiBaseUrl/api/usuario/perfil-completo';
  static const String misTicketsEndpoint =
      '$apiBaseUrl/api/usuario/mis-tickets';
  static const String generarCodigoEndpoint =
      '$apiBaseUrl/api/usuario/generar-codigo-consumo';
  static const String historialTicketsEndpoint =
      '$apiBaseUrl/api/usuario/historial-tickets';

  // API Endpoints para Restaurante
  static const String restaurantePerfilEndpoint =
      '$apiBaseUrl/api/restaurante/perfil';
  static const String restauranteEstablecimientoEndpoint =
      '$apiBaseUrl/api/restaurante/mi-establecimiento';
  static const String restauranteTransaccionesHoyEndpoint =
      '$apiBaseUrl/api/restaurante/transacciones-hoy';
  static const String restauranteEstadisticasEndpoint =
      '$apiBaseUrl/api/restaurante/estadisticas';
  static const String restauranteActualizarPerfilEndpoint =
      '$apiBaseUrl/api/restaurante/actualizar-perfil';
  static const String restauranteCambiarPasswordEndpoint =
      '$apiBaseUrl/api/restaurante/cambiar-password';
  static const String restauranteGenerarReportePdfEndpoint =
      '/api/restaurante/generar-reporte-pdf';
  static const String restauranteValidarCodigoEndpoint =
      '$apiBaseUrl/api/restaurante/validar-codigo';

  // Secure Storage Keys
  static const String tokenKey = 'jwt_token';
  static const String userIdKey = 'user_id';
  static const String userRolKey = 'user_rol';
  static const String userTipoKey = 'user_tipo';
  static const String userNombresKey = 'user_nombres';
  static const String userApellidosKey = 'user_apellidos';
  static const String establecimientoNombreKey = 'establecimiento_nombre';

  // Valores del API
  static const String tipoPolicia = 'Policia';
  static const String tipoRestaurante = 'Restaurante';

  // HTTP Settings
  static const int timeoutSeconds =
      30; // Aumentado para dar más tiempo a las peticiones
}
