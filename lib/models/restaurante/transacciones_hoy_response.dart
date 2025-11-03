import 'package:finish_tesis/models/restaurante/transaccion.dart';

class TransaccionesHoyResponse {
  final String fecha;
  final int totalTransacciones;
  final double montoTotal;
  final List<Transaccion> transacciones;

  TransaccionesHoyResponse({
    required this.fecha,
    required this.totalTransacciones,
    required this.montoTotal,
    required this.transacciones,
  });

  factory TransaccionesHoyResponse.fromJson(Map<String, dynamic> json) {
    return TransaccionesHoyResponse(
      fecha: json['fecha'] ?? '',
      totalTransacciones: json['totalTransacciones'] ?? 0,
      montoTotal: (json['montoTotal'] as num?)?.toDouble() ?? 0.0,
      transacciones: json['transacciones'] != null
          ? List<Transaccion>.from(
              json['transacciones'].map((x) => Transaccion.fromJson(x)),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fecha': fecha,
      'totalTransacciones': totalTransacciones,
      'montoTotal': montoTotal,
      'transacciones': transacciones.map((e) => e.toJson()).toList(),
    };
  }
}
