import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api_service.dart';
import '../auth_service.dart';
import '../../utils/constants.dart';
import '../../models/restaurante/perfil_restaurante.dart';
import '../../models/restaurante/establecimiento_info.dart';
import '../../models/restaurante/transacciones_hoy_response.dart';
import '../../models/restaurante/estadisticas_restaurante.dart';
import '../../models/restaurante/actualizar_perfil.dart';
import '../../models/restaurante/cambiar_password.dart';
import '../../models/restaurante/pre_validacion_response.dart';
import '../../models/restaurante/validacion_completa_response.dart';

class SessionExpiredException implements Exception {
  final String message;
  SessionExpiredException(this.message);
  @override
  String toString() => message;
}

class RestauranteService {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  final storage = FlutterSecureStorage();

  // Obtener el perfil completo del restaurante
  Future<PerfilRestaurante> getPerfil() async {
    try {
      final response = await _apiService.get(
        Constants.restaurantePerfilEndpoint,
      );

      if (response['success'] == true) {
        return PerfilRestaurante.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al obtener perfil');
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Obtener información del establecimiento
  Future<EstablecimientoInfo> getMiEstablecimiento() async {
    try {
      final response = await _apiService.get(
        Constants.restauranteEstablecimientoEndpoint,
      );

      if (response['success'] == true) {
        return EstablecimientoInfo.fromJson(response['data']);
      } else {
        throw Exception(
          response['message'] ?? 'Error al obtener establecimiento',
        );
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Obtener transacciones del día
  Future<TransaccionesHoyResponse> getTransaccionesHoy() async {
    try {
      final response = await _apiService.get(
        Constants.restauranteTransaccionesHoyEndpoint,
      );

      if (response['success'] == true) {
        return TransaccionesHoyResponse.fromJson(response['data']);
      } else {
        throw Exception(
          response['message'] ?? 'Error al obtener transacciones del día',
        );
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Obtener estadísticas
  Future<EstadisticasRestaurante> getEstadisticas({
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) async {
    try {
      var endpoint = Constants.restauranteEstadisticasEndpoint;

      // Añadir parámetros de consulta si se proporcionan
      if (fechaInicio != null && fechaFin != null) {
        final inicio = fechaInicio.toIso8601String().split(
          'T',
        )[0]; // YYYY-MM-DD
        final fin = fechaFin.toIso8601String().split('T')[0]; // YYYY-MM-DD
        endpoint += '?fechaInicio=$inicio&fechaFin=$fin';
      }

      final response = await _apiService.get(endpoint);

      if (response['success'] == true) {
        return EstadisticasRestaurante.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al obtener estadísticas');
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Actualizar perfil
  Future<ActualizarPerfilResponse> actualizarPerfil({
    required String nombres,
    required String apellidos,
    required String telefono,
    required String cargo,
  }) async {
    try {
      final body = {
        'nombres': nombres,
        'apellidos': apellidos,
        'telefono': telefono,
        'cargo': cargo,
      };

      final response = await _apiService.put(
        Constants.restauranteActualizarPerfilEndpoint,
        body: body,
      );

      if (response['success'] == true) {
        return ActualizarPerfilResponse.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al actualizar perfil');
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Cambiar contraseña
  Future<CambiarPasswordResponse> cambiarPassword({
    required String passwordActual,
    required String passwordNueva,
    required String confirmarPassword,
  }) async {
    try {
      final body = {
        'passwordActual': passwordActual,
        'passwordNueva': passwordNueva,
        'confirmarPassword': confirmarPassword,
      };

      final response = await _apiService.post(
        Constants.restauranteCambiarPasswordEndpoint,
        body: body,
      );

      if (response['success'] == true) {
        return CambiarPasswordResponse.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al cambiar contraseña');
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Generar reporte PDF
  Future<Uint8List> generarReportePdf({String tipo = 'diario'}) async {
    try {
      final token = await storage.read(key: 'jwt_token');
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      final response = await http
          .get(
            Uri.parse(
              '${Constants.apiBaseUrl}${Constants.restauranteGenerarReportePdfEndpoint}?tipo=$tipo',
            ),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/pdf',
            },
          )
          .timeout(Duration(seconds: 30)); // Mayor timeout para PDFs

      if (response.statusCode == 401) {
        await _authService.logout();
        throw SessionExpiredException('Sesión expirada');
      }

      if (response.statusCode != 200) {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Error al generar el reporte');
      }

      return response.bodyBytes;
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Validar código de consumo (Paso 1 - Pre-validación sin DNI)
  Future<PreValidacionResponse> preValidarCodigo({
    required String codigo,
  }) async {
    try {
      final body = {'codigo': codigo};

      final response = await _apiService.post(
        Constants.restauranteValidarCodigoEndpoint,
        body: body,
      );

      if (response['success'] == true) {
        return PreValidacionResponse.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al validar código');
      }
    } catch (e) {
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }

  // Validar código de consumo con DNI (Paso 2 - Validación completa)
  Future<ValidacionCompletaResponse> validarCodigoConDni({
    required String codigo,
    required String dni,
  }) async {
    try {
      final body = {
        'codigo': codigo,
        'dniPolicia': dni,
      }; // ← Cambiar 'dni' a 'dniPolicia'

      print('🔍 Enviando validación con DNI: $body');

      final response = await _apiService.post(
        Constants
            .restauranteValidarCodigoEndpoint, // ← NO agregar /confirmar, es el mismo endpoint
        body: body,
      );

      print('📥 Respuesta del servidor: $response');

      if (response['success'] == true) {
        if (response['data'] == null) {
          throw Exception('El servidor no envió datos en la respuesta');
        }
        return ValidacionCompletaResponse.fromJson(response['data']);
      } else {
        throw Exception(
          response['message'] ?? 'Error al confirmar validación del código',
        );
      }
    } catch (e) {
      print('❌ Error en validarCodigoConDni: $e');
      if (e is SessionExpiredException) {
        await _authService.logout();
      }
      rethrow;
    }
  }
}
