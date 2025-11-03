import 'package:finish_tesis/models/restaurante/estadisticas_establecimiento.dart';

class EstablecimientoInfo {
  final int id;
  final String ruc;
  final String razonSocial;
  final String nombreComercial;
  final String direccion;
  final String telefono;
  final String emailContacto;
  final String estado;
  final DateTime fechaAfiliacion;
  final EstadisticasEstablecimiento? estadisticas;

  EstablecimientoInfo({
    required this.id,
    required this.ruc,
    required this.razonSocial,
    required this.nombreComercial,
    required this.direccion,
    required this.telefono,
    required this.emailContacto,
    required this.estado,
    required this.fechaAfiliacion,
    this.estadisticas,
  });

  factory EstablecimientoInfo.fromJson(Map<String, dynamic> json) {
    // Preparar un objeto para las estadísticas que pueda manejar diferentes formatos
    Map<String, dynamic> estadisticasData = {};

    try {
      // Caso 1: Las estadísticas están en el nivel principal
      if (json.containsKey('transaccionesHoy') ||
          json.containsKey('transaccionesEsteMes') ||
          json.containsKey('montoTotalMes')) {
        estadisticasData = {
          'transaccionesHoy': json['transaccionesHoy'] ?? 0,
          'transaccionesEsteMes': json['transaccionesEsteMes'] ?? 0,
          'montoTotalMes': json['montoTotalMes'] ?? 0.0,
        };
      }
      // Caso 2: Las estadísticas están en un objeto anidado
      else if (json['estadisticas'] != null && json['estadisticas'] is Map) {
        estadisticasData = json['estadisticas'] as Map<String, dynamic>;
      }
      // Caso 3: Las estadísticas están en otro formato
      else {
        // Intenta obtener datos de cualquier propiedad que pueda contener información estadística
        // Busca propiedades que puedan tener nombres similares
        for (final key in json.keys) {
          if (key.toLowerCase().contains('transaccion') ||
              key.toLowerCase().contains('monto') ||
              key.toLowerCase().contains('estadistica')) {
            if (json[key] is num) {
              estadisticasData[key] = json[key];
            }
          }
        }
      }
    } catch (e) {
      print('Error al procesar estadísticas en EstablecimientoInfo: $e');
    }

    // Obtener fecha de afiliación de manera segura
    DateTime fechaAfiliacion;
    try {
      if (json['fechaAfiliacion'] != null &&
          json['fechaAfiliacion'].toString().isNotEmpty) {
        fechaAfiliacion = DateTime.parse(json['fechaAfiliacion'].toString());
      } else {
        fechaAfiliacion = DateTime.now();
      }
    } catch (e) {
      print('Error al parsear fecha de afiliación: $e');
      fechaAfiliacion = DateTime.now();
    }

    return EstablecimientoInfo(
      id: json['id'] ?? 0,
      ruc: json['ruc'] ?? '',
      razonSocial: json['razonSocial'] ?? '',
      nombreComercial: json['nombreComercial'] ?? '',
      direccion: json['direccion'] ?? '',
      telefono: json['telefono'] ?? '',
      emailContacto: json['emailContacto'] ?? '',
      estado: json['estado'] ?? 'Activo',
      fechaAfiliacion: fechaAfiliacion,
      estadisticas: estadisticasData.isNotEmpty
          ? EstadisticasEstablecimiento.fromJson(estadisticasData)
          : EstadisticasEstablecimiento(
              transaccionesHoy: 0,
              transaccionesEsteMes: 0,
              montoTotalMes: 0.0,
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ruc': ruc,
      'razonSocial': razonSocial,
      'nombreComercial': nombreComercial,
      'direccion': direccion,
      'telefono': telefono,
      'emailContacto': emailContacto,
      'estado': estado,
      'fechaAfiliacion': fechaAfiliacion.toIso8601String(),
      'estadisticas': estadisticas?.toJson(),
    };
  }
}
