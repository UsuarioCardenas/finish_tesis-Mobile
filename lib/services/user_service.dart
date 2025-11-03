import '../models/user.dart';
import '../models/stats.dart';
import '../models/perfil_completo.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'local_data_loader.dart';

class UserService {
  final ApiService _apiService = ApiService();
  final LocalDataLoader _loader;

  UserService({LocalDataLoader? loader})
    : _loader = loader ?? const LocalDataLoader();

  // Método para obtener el perfil completo del usuario
  Future<PerfilCompleto> fetchPerfilCompleto() async {
    try {
      final response = await _apiService.get(Constants.perfilPoliciaEndpoint);

      if (response['success'] == true) {
        return PerfilCompleto.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al obtener el perfil');
      }
    } catch (e) {
      // En caso de error, usamos datos locales para desarrollo
      print('Error al obtener perfil: $e');

      final data = await _loader.loadJson('assets/data/user_sample.json');
      final user = User.fromJson(data['profile'] as Map<String, dynamic>);
      final stats = Stats.fromJson(data['stats'] as Map<String, dynamic>);

      return PerfilCompleto(usuario: user, estadisticas: stats);
    }
  }

  // Métodos de compatibilidad con código existente
  Future<User> fetchProfile() async {
    try {
      final perfil = await fetchPerfilCompleto();
      return perfil.usuario;
    } catch (e) {
      final data = await _loader.loadJson('assets/data/user_sample.json');
      return User.fromJson(data['profile'] as Map<String, dynamic>);
    }
  }

  Future<Stats> fetchStats() async {
    try {
      final perfil = await fetchPerfilCompleto();
      return perfil.estadisticas;
    } catch (e) {
      final data = await _loader.loadJson('assets/data/user_sample.json');
      return Stats.fromJson(data['stats'] as Map<String, dynamic>);
    }
  }
}
