import '../models/perfil_completo.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'local_data_loader.dart';

/// NOTA: Este servicio está deprecado. Usar ProfileService en su lugar.
/// Se mantiene por compatibilidad pero ya no es compatible con el nuevo modelo de datos.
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
        return PerfilCompleto.fromJson(response);
      } else {
        throw Exception(response['message'] ?? 'Error al obtener el perfil');
      }
    } catch (e) {
      print('Error al obtener perfil: $e');
      rethrow;
    }
  }
}
