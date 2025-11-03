import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class StorageService {
  final storage = const FlutterSecureStorage();

  // Métodos para escribir datos
  Future<void> setToken(String token) async {
    await storage.write(key: Constants.tokenKey, value: token);
  }

  Future<void> setUserId(String userId) async {
    await storage.write(key: Constants.userIdKey, value: userId);
  }

  Future<void> setUserRol(String rol) async {
    await storage.write(key: Constants.userRolKey, value: rol);
  }

  Future<void> setUserTipo(String tipo) async {
    await storage.write(key: Constants.userTipoKey, value: tipo);
  }

  Future<void> setUserNombres(String nombres) async {
    await storage.write(key: Constants.userNombresKey, value: nombres);
  }

  Future<void> setUserApellidos(String apellidos) async {
    await storage.write(key: Constants.userApellidosKey, value: apellidos);
  }

  Future<void> setEstablecimientoNombre(String nombre) async {
    await storage.write(key: Constants.establecimientoNombreKey, value: nombre);
  }

  // Métodos para leer datos
  Future<String?> getToken() async {
    return await storage.read(key: Constants.tokenKey);
  }

  Future<String?> getUserId() async {
    return await storage.read(key: Constants.userIdKey);
  }

  Future<String?> getUserRol() async {
    return await storage.read(key: Constants.userRolKey);
  }

  Future<String?> getUserTipo() async {
    return await storage.read(key: Constants.userTipoKey);
  }

  Future<String?> getUserNombres() async {
    return await storage.read(key: Constants.userNombresKey);
  }

  Future<String?> getUserApellidos() async {
    return await storage.read(key: Constants.userApellidosKey);
  }

  Future<String?> getEstablecimientoNombre() async {
    return await storage.read(key: Constants.establecimientoNombreKey);
  }

  // Método para comprobar si el usuario está logueado
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Método para limpiar todos los datos almacenados (logout)
  Future<void> clearAll() async {
    await storage.deleteAll();
  }
}
