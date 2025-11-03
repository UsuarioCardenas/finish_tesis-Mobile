import '../models/ticket.dart';
import '../models/mis_tickets_response.dart';
import '../models/codigo_consumo_response.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'local_data_loader.dart';

class TicketService {
  final ApiService _apiService = ApiService();
  final LocalDataLoader _loader;

  TicketService({LocalDataLoader? loader})
    : _loader = loader ?? const LocalDataLoader();

  // Método para obtener todos los tickets (activos, usados, expirados)
  Future<MisTicketsResponse> fetchMisTickets() async {
    try {
      final response = await _apiService.get(Constants.misTicketsEndpoint);

      if (response['success'] == true) {
        return MisTicketsResponse.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Error al obtener tickets');
      }
    } catch (e) {
      print('Error al obtener tickets: $e');

      // En caso de error, usamos datos locales para desarrollo
      final data = await _loader.loadJson('assets/data/tickets_sample.json');
      return MisTicketsResponse.fromJson(data);
    }
  }

  // Método para generar un código de consumo para un ticket
  Future<CodigoConsumoResponse> generarCodigoConsumo(String ticketId) async {
    try {
      final response = await _apiService.post(
        Constants.generarCodigoEndpoint,
        body: {'ticketId': ticketId},
      );

      return CodigoConsumoResponse.fromJson(response);
    } catch (e) {
      print('Error al generar código de consumo: $e');
      return CodigoConsumoResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Métodos de compatibilidad con código existente
  Future<List<Ticket>> getActiveTickets() async {
    try {
      final ticketsResponse = await fetchMisTickets();
      return ticketsResponse.activos;
    } catch (e) {
      final data = await _loader.loadJson('assets/data/tickets_sample.json');
      final list = (data['activos'] as List?) ?? [];
      return list
          .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Future<List<Ticket>> getUsedTickets() async {
    try {
      final ticketsResponse = await fetchMisTickets();
      return ticketsResponse.usados;
    } catch (e) {
      final data = await _loader.loadJson('assets/data/tickets_sample.json');
      final list = (data['usados'] as List?) ?? [];
      return list
          .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Future<List<Ticket>> getExpiredTickets() async {
    try {
      final ticketsResponse = await fetchMisTickets();
      return ticketsResponse.expirados;
    } catch (e) {
      final data = await _loader.loadJson('assets/data/tickets_sample.json');
      final list = (data['expirados'] as List?) ?? [];
      return list
          .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }
}
