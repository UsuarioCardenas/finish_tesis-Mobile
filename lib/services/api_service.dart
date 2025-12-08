import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import 'auth_service.dart';
import 'storage_service.dart';

class ApiService {
  final StorageService _storageService = StorageService();
  final AuthService _authService = AuthService();

  // Comprobación de conectividad antes de hacer peticiones
  Future<bool> _checkConnectivity() async {
    try {
      // Intenta resolver el nombre de host de nuestro propio servidor
      // en lugar de depender de sitios externos como Google
      final apiUri = Uri.parse(Constants.apiBaseUrl);
      await InternetAddress.lookup(apiUri.host);
      return true;
    } catch (e) {
      print('Error al verificar conectividad: $e');
      return false;
    }
  }

  // Método para realizar peticiones GET autenticadas con reintentos
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    int retries = 2,
  }) async {
    // Verificar conectividad antes de intentar la petición
    if (await _checkConnectivity() == false) {
      return {
        'success': false,
        'message': 'Sin conexión a internet',
        'errors': ['Verifique su conexión de red e intente nuevamente'],
      };
    }

    try {
      final token = await _storageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      // Construir la URL con los parámetros de consulta si se proporcionan
      Uri uri = Uri.parse(endpoint);
      if (queryParams != null) {
        uri = uri.replace(
          queryParameters: queryParams.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        );
      }

      print('🌐 Realizando petición GET a: $uri');
      print('🔑 Token: ${token.substring(0, min(20, token.length))}...');

      // Para servidor de producción con SSL válido, usar cliente HTTP estándar
      final response = await http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Connection': 'keep-alive',
              'Accept': 'application/json',
            },
          )
          .timeout(Duration(seconds: Constants.timeoutSeconds));

      return _handleResponse(response);
    } catch (e) {
      if (retries > 0) {
        print(
          'Error en la petición GET. Reintentando... ($retries reintentos restantes): $e',
        );
        await Future.delayed(
          Duration(seconds: 2),
        ); // Esperar antes de reintentar
        return get(
          endpoint,
          queryParams: queryParams, // Usar el parámetro correcto
          retries: retries - 1,
        );
      }
      return _handleError(e);
    }
  }

  // Método para realizar peticiones POST autenticadas
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    int retries = 2,
  }) async {
    // Verificar conectividad antes de intentar la petición
    if (await _checkConnectivity() == false) {
      return {
        'success': false,
        'message': 'Sin conexión a internet',
        'errors': ['Verifique su conexión de red e intente nuevamente'],
      };
    }

    try {
      final token = await _storageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      print('🌐 Realizando petición POST a: $endpoint');
      print('🔑 Token: ${token.substring(0, min(20, token.length))}...');
      if (body != null) {
        print('📦 Body: ${jsonEncode(body)}');
      }

      // Para servidor de producción con SSL válido, usar cliente HTTP estándar
      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Connection': 'keep-alive',
              'Accept': 'application/json',
            },
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(seconds: Constants.timeoutSeconds));

      return _handleResponse(response);
    } catch (e) {
      if (retries > 0) {
        print(
          'Error en la petición POST. Reintentando... ($retries reintentos restantes): $e',
        );
        await Future.delayed(
          Duration(seconds: 1),
        ); // Esperar antes de reintentar
        return post(endpoint, body: body, retries: retries - 1);
      }
      return _handleError(e);
    }
  }

  // Método para realizar peticiones PUT autenticadas
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    int retries = 2,
  }) async {
    // Verificar conectividad antes de intentar la petición
    if (await _checkConnectivity() == false) {
      return {
        'success': false,
        'message': 'Sin conexión a internet',
        'errors': ['Verifique su conexión de red e intente nuevamente'],
      };
    }

    try {
      final token = await _storageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      print('🌐 Realizando petición PUT a: $endpoint');
      print('🔑 Token: ${token.substring(0, min(20, token.length))}...');
      if (body != null) {
        print('📦 Body: ${jsonEncode(body)}');
      }

      // Para servidor de producción con SSL válido, usar cliente HTTP estándar
      final response = await http
          .put(
            Uri.parse(endpoint),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Connection': 'keep-alive',
              'Accept': 'application/json',
            },
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(seconds: Constants.timeoutSeconds));

      return _handleResponse(response);
    } catch (e) {
      if (retries > 0) {
        print(
          'Error en la petición PUT. Reintentando... ($retries reintentos restantes): $e',
        );
        await Future.delayed(
          Duration(seconds: 1),
        ); // Esperar antes de reintentar
        return put(endpoint, body: body, retries: retries - 1);
      }
      return _handleError(e);
    }
  }

  // Método para manejar la respuesta HTTP
  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    // Log detallado para debugging
    print('📡 ${response.request?.url.path}: ${response.statusCode}');
    print('📦 Response body length: ${response.body.length}');
    if (response.body.isNotEmpty) {
      print(
        '📦 Response body: ${response.body.substring(0, min(500, response.body.length))}',
      );
    }
    print('🔒 Response headers: ${response.headers}');

    // Manejar 401 antes de verificar si el body está vacío
    if (response.statusCode == 401) {
      print('⚠️ Token expirado o inválido (401)');
      await _authService.logout();
      throw UnauthorizedException(
        'Sesión expirada. Por favor, inicie sesión nuevamente.',
      );
    }

    // Verificar respuestas vacías
    if (response.body.isEmpty) {
      print(
        '⚠️ El servidor devolvió respuesta vacía para código ${response.statusCode}',
      );
      // Si no es error, retornar éxito vacío
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'message': 'Operación exitosa'};
      }
      // Si es error, retornar error genérico
      return {
        'success': false,
        'message': 'El servidor devolvió una respuesta vacía',
        'errors': ['No se recibió contenido del servidor'],
      };
    }

    // Intentar parsear la respuesta como JSON
    Map<String, dynamic> responseData;
    try {
      responseData = jsonDecode(response.body);
    } catch (e) {
      print('Error al decodificar JSON: $e');
      // Si hay error en el parseo, crear una respuesta de error
      return {
        'success': false,
        'message': 'Formato de respuesta inválido',
        'errors': [
          'No se pudo interpretar la respuesta del servidor: ${response.body.substring(0, min(100, response.body.length))}...',
        ],
      };
    }

    // Manejar otros códigos de error HTTP
    if (response.statusCode >= 400) {
      // Otros errores HTTP (que no sean 401, ya fue manejado arriba)
      String errorMessage = responseData['message'] ?? 'Ha ocurrido un error';
      throw HttpException(errorMessage);
    }

    return responseData;
  }

  // Método para manejar errores generales
  Map<String, dynamic> _handleError(dynamic error) {
    String errorMessage = 'Ha ocurrido un error';

    if (error is SocketException || error is HttpException) {
      errorMessage =
          'No se puede conectar al servidor. Verifique su conexión a internet.';
    } else if (error is TimeoutException) {
      errorMessage =
          'La conexión ha tardado demasiado. Por favor, inténtelo de nuevo.';
    } else if (error is UnauthorizedException) {
      errorMessage = error.message;
    } else {
      errorMessage = error.toString();
    }

    return {'success': false, 'message': errorMessage};
  }
}

// Excepción personalizada para errores de autenticación
class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
