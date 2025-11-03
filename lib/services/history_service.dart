import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/history_entry.dart';
import '../utils/constants.dart';
import 'api_service.dart';

class HistoryService {
  final ApiService _apiService = ApiService();

  HistoryService();

  /// Método para obtener el historial de tickets del usuario
  /// desde el endpoint real
  Future<HistorialResponse> fetchHistorialCompleto() async {
    try {
      print(
        'Obteniendo historial desde: ${Constants.historialTicketsEndpoint}',
      );
      final response = await _apiService.get(
        Constants.historialTicketsEndpoint,
      );

      print('Respuesta historial: ${response['success']}');

      if (response['success'] == true) {
        // Verificamos la estructura de la respuesta
        final data = response['data'];
        print('Estructura de datos historial: ${data.keys.toList()}');

        // Adaptamos la respuesta según la estructura que venga del API
        Map<String, dynamic> adaptedData;

        if (data['periodos'] != null) {
          print('Formato API actual detectado con "periodos"');
          adaptedData = data;
        } else if (data['historial'] != null) {
          print('Formato API con "historial" detectado');
          // Si la API devuelve una estructura diferente, adaptarla a la que esperamos
          adaptedData = {
            'Esta Semana': data['historial']['semana'] ?? [],
            'Este Mes': data['historial']['mes'] ?? [],
            'Trimestre': data['historial']['trimestre'] ?? [],
            'Personalizado': data['historial']['personalizado'] ?? [],
          };
        } else {
          // Si no hay una estructura reconocible, usar el formato directo
          print('Formato API no reconocido, usando completo');
          adaptedData = data;
        }

        return HistorialResponse.fromJson(adaptedData);
      } else {
        throw Exception(response['message'] ?? 'Error al obtener historial');
      }
    } catch (e) {
      print('Error al obtener historial: $e');

      // En caso de error, usamos datos locales para desarrollo
      print('Usando datos locales como fallback');
      final raw = await rootBundle.loadString(
        'assets/data/history_sample.json',
      );
      final data = json.decode(raw) as Map<String, dynamic>;

      return HistorialResponse.fromJson(data);
    }
  }

  /// Método de compatibilidad con código existente
  Future<List<HistoryEntry>> fetchHistory({String period = 'Este Mes'}) async {
    try {
      final historial = await fetchHistorialCompleto();
      return historial.getEntriesForPeriod(period);
    } catch (e) {
      // Fallback a datos locales
      final raw = await rootBundle.loadString(
        'assets/data/history_sample.json',
      );
      final data = json.decode(raw) as Map<String, dynamic>;

      final list = (data[period] as List?) ?? [];
      return list
          .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }
}
