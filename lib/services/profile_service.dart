import '../models/perfil_completo.dart';
import '../models/user.dart';
import '../models/stats.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'storage_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Future<PerfilCompleto> fetchPerfilCompleto() async {
    try {
      final response = await _apiService.get(Constants.perfilPoliciaEndpoint);

      if (response['success'] == true) {
        // Verificamos si la respuesta tiene el formato esperado o el nuevo formato
        final data = response['data'];

        // Imprimimos la estructura de datos para depuración
        print('Estructura de datos recibida: ${data.keys.toList()}');

        if (data['informacionPersonal'] != null) {
          // Nuevo formato: adaptamos la estructura para que coincida con nuestro modelo
          final Map<String, dynamic> adaptedData = {
            'usuario': {
              'id': data['informacionPersonal']['id'] ?? '',
              'dni': data['informacionPersonal']['dni'] ?? '',
              'nombres': data['informacionPersonal']['nombres'] ?? '',
              'apellidos': data['informacionPersonal']['apellidos'] ?? '',
              'email': data['informacionPersonal']['email'] ?? '',
              'grado': data['informacionPersonal']['grado'],
              'rol': 'Beneficiario', // Valor por defecto
            },
            'estadisticas':
                data['estadisticas'] ??
                {
                  'ticketsActive': 0,
                  'ticketsUsedThisMonth': 0,
                  'ahorroTotal': 'S/ 0',
                  'percentBetter': '0%',
                },
            'roles': data['roles'] ?? ['Beneficiario'],
          };

          print(
            'Datos adaptados - ID: "${adaptedData['usuario']['id']}", Nombres: "${adaptedData['usuario']['nombres']}"',
          );
          return PerfilCompleto.fromJson(adaptedData);
        } else {
          // Formato original
          return PerfilCompleto.fromJson(data);
        }
      } else {
        // Si el servidor devolvió un error, intentamos construir un perfil básico
        // con la información almacenada localmente
        return await _buildBasicProfileFromStorage();
      }
    } catch (e) {
      print('Error al obtener perfil completo: $e');

      // En caso de error, intentamos construir un perfil básico
      return await _buildBasicProfileFromStorage();
    }
  }

  // Método para construir un perfil básico con datos almacenados localmente
  Future<PerfilCompleto> _buildBasicProfileFromStorage() async {
    try {
      final nombres = await _storageService.getUserNombres();
      final apellidos = await _storageService.getUserApellidos();
      final userId = await _storageService.getUserId();
      final userRol = await _storageService.getUserRol();

      // Verificar si tenemos al menos los datos básicos necesarios
      if (nombres == null ||
          nombres.isEmpty ||
          userId == null ||
          userId.isEmpty) {
        throw Exception(
          'No se encontraron datos de usuario almacenados localmente',
        );
      }

      // Imprimir datos para depuración
      print(
        'Construyendo perfil básico - ID: "$userId", Nombres: "$nombres", Apellidos: "$apellidos"',
      );

      // Construir un usuario básico con los datos almacenados
      final usuario = User(
        id: userId,
        dni: '00000000', // DNI predeterminado si no está disponible
        nombres: nombres,
        apellidos: apellidos ?? '',
        email: '', // No tenemos email almacenado
        grado: 'Oficial PNP', // Valor por defecto
        rol: userRol ?? 'Beneficiario',
        establecimiento: null,
      );

      // Estadísticas por defecto
      final stats = Stats(
        ticketsActive: 0,
        ticketsUsedThisMonth: 0,
        ahorroTotal: 'S/ 0',
        percentBetter: '0%',
      );

      // Construir perfil básico
      return PerfilCompleto(
        usuario: usuario,
        estadisticas: stats,
        roles: [userRol ?? 'Beneficiario'],
        establecimiento: null,
      );
    } catch (e) {
      print('Error al construir perfil básico: $e');

      // Si todo falla, devolver un perfil con datos temporales para evitar errores en la UI
      final usuario = User(
        id: 'temp_id_${DateTime.now().millisecondsSinceEpoch}',
        dni: '00000000',
        nombres: 'Usuario',
        apellidos: 'Temporal',
        email: 'usuario@ejemplo.com',
        rol: 'Beneficiario',
        grado: 'Oficial PNP',
      );

      final stats = Stats(
        ticketsActive: 0,
        ticketsUsedThisMonth: 0,
        ahorroTotal: 'S/ 0',
        percentBetter: '0%',
      );

      return PerfilCompleto(
        usuario: usuario,
        estadisticas: stats,
        roles: ['Beneficiario'],
      );
    }
  }
}
