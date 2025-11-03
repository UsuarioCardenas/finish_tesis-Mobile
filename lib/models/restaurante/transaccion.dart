import 'package:finish_tesis/models/restaurante/policia.dart';

class Transaccion {
  final int id;
  final String codigoTicket;
  final DateTime fechaTransaccion;
  final String tipo;
  final double monto;
  final String observaciones;
  final Policia policia;

  Transaccion({
    required this.id,
    required this.codigoTicket,
    required this.fechaTransaccion,
    required this.tipo,
    required this.monto,
    required this.observaciones,
    required this.policia,
  });

  factory Transaccion.fromJson(Map<String, dynamic> json) {
    return Transaccion(
      id: json['id'] ?? 0,
      codigoTicket: json['codigoTicket'] ?? '',
      fechaTransaccion: json['fechaTransaccion'] != null
          ? DateTime.parse(json['fechaTransaccion'])
          : DateTime.now(),
      tipo: json['tipo'] ?? 'Consumo',
      monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
      observaciones: json['observaciones'] ?? '',
      policia: Policia.fromJson(json['policia'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigoTicket': codigoTicket,
      'fechaTransaccion': fechaTransaccion.toIso8601String(),
      'tipo': tipo,
      'monto': monto,
      'observaciones': observaciones,
      'policia': policia.toJson(),
    };
  }
}
