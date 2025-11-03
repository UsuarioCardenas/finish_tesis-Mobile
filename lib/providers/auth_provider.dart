import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;
  String? _userType;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  String? get userType => _userType;

  // Constructor que verifica el estado de autenticación inicial
  AuthProvider() {
    _checkAuthentication();
  }

  // Método para verificar si el usuario está autenticado
  Future<void> _checkAuthentication() async {
    _isLoading = true;
    notifyListeners();

    _isAuthenticated = await _authService.isAuthenticated();
    if (_isAuthenticated) {
      _userType = await _authService.getUserType();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Método para iniciar sesión
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(email, password);

      if (response.success) {
        _isAuthenticated = true;
        _userType = response.data?.tipoUsuario;
      } else {
        _errorMessage = response.message;
        if (response.errors != null && response.errors!.isNotEmpty) {
          _errorMessage = response.errors!.join(", ");
        }
      }

      _isLoading = false;
      notifyListeners();

      return response.success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Método para cerrar sesión
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();

    _isAuthenticated = false;
    _userType = null;
    _isLoading = false;
    notifyListeners();
  }

  // Método para comprobar si el usuario es policía
  bool isPolicia() {
    return _userType == Constants.tipoPolicia;
  }

  // Método para comprobar si el usuario es restaurante
  bool isRestaurante() {
    return _userType == Constants.tipoRestaurante;
  }
}
