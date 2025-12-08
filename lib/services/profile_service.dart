import '../models/perfil_completo.dart';
import '../utils/constants.dart';
import 'api_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();

  Future<PerfilCompleto> fetchPerfilCompleto() async {
    try {
      final response = await _apiService.get(Constants.perfilPoliciaEndpoint);

      if (response['success'] == true) {
        // El modelo ahora parsea directamente el JSON del backend
        print('Respuesta del backend recibida exitosamente');
        return PerfilCompleto.fromJson(response);
      } else {
        throw Exception('Error al obtener perfil del servidor');
      }
    } catch (e) {
      print('Error al obtener perfil completo: $e');
      rethrow;
    }
  }
}
