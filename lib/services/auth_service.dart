import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../utils/constants.dart';
import 'storage_service.dart';

class AuthService {
  final StorageService _storageService = StorageService();

  // Método para iniciar sesión
  Future<LoginResponse> login(String email, String password) async {
    try {
      print("Intentando conectar a: ${Constants.loginEndpoint}");
      print("Email: $email");
      print("Password length: ${password.length}");

      final response = await http
          .post(
            Uri.parse(Constants.loginEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(
              LoginRequest(email: email, password: password).toJson(),
            ),
          )
          .timeout(Duration(seconds: Constants.timeoutSeconds));

      print("✅ Respuesta recibida! Status: ${response.statusCode}");
      print("📦 Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final loginResponse = LoginResponse.fromJson(responseData);

        if (loginResponse.success) {
          // Guardar token y datos del usuario
          await _storageService.setToken(loginResponse.data!.token);
          await _storageService.setUserId(loginResponse.data!.user.id);
          await _storageService.setUserRol(loginResponse.data!.user.rol);
          await _storageService.setUserTipo(loginResponse.data!.tipoUsuario);
          await _storageService.setUserNombres(
            loginResponse.data!.user.nombres,
          );
          await _storageService.setUserApellidos(
            loginResponse.data!.user.apellidos,
          );

          // Guardar info del establecimiento si es restaurante
          if (loginResponse.data!.user.establecimiento != null) {
            await _storageService.setEstablecimientoNombre(
              loginResponse.data!.user.establecimiento!.nombreComercial,
            );
          }
        }
        return loginResponse;
      } else {
        // Intentar parsear el error del servidor
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          String errorMessage = 'Error del servidor: ${response.statusCode}';
          List<String> errors = [];

          if (errorData['title'] != null) {
            errorMessage = errorData['title'];
          }
          if (errorData['errors'] != null) {
            final errorsMap = errorData['errors'] as Map<String, dynamic>;
            errorsMap.forEach((key, value) {
              if (value is List) {
                errors.addAll(value.map((e) => e.toString()));
              }
            });
          }

          return LoginResponse(
            success: false,
            message: errorMessage,
            errors: errors.isEmpty ? ['Credenciales inválidas'] : errors,
          );
        } catch (e) {
          return LoginResponse(
            success: false,
            message: 'Error del servidor: ${response.statusCode}',
            errors: [response.body],
          );
        }
      }
    } catch (e) {
      print("Error de conexión: $e");

      // Proporcionar un mensaje de error más amigable
      String mensaje = 'Error de conexión al servidor';

      if (e.toString().contains('SocketException')) {
        mensaje =
            'No se pudo conectar al servidor. Verifica que esté en ejecución.';
      } else if (e.toString().contains('certificate')) {
        mensaje =
            'Error de certificado SSL. Usando conexión insegura en modo desarrollo.';
      } else if (e.toString().contains('timeout')) {
        mensaje = 'El servidor tardó demasiado en responder.';
      }

      return LoginResponse(
        success: false,
        message: mensaje,
        errors: [e.toString()],
      );
    }
  }

  // Método para verificar si el usuario está autenticado
  Future<bool> isAuthenticated() async {
    // Siempre verificar la autenticación real
    return await _storageService.isLoggedIn();
  }

  // Método para obtener el tipo de usuario (Policia o Restaurante)
  Future<String?> getUserType() async {
    // Siempre obtener el tipo de usuario real
    return await _storageService.getUserTipo();
  }

  // Método para cerrar sesión
  Future<void> logout() async {
    await _storageService.clearAll();
  }
}
