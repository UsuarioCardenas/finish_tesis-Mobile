class EstadisticasEstablecimiento {
  final int transaccionesHoy;
  final int transaccionesEsteMes;
  final double montoTotalMes;

  EstadisticasEstablecimiento({
    required this.transaccionesHoy,
    required this.transaccionesEsteMes,
    required this.montoTotalMes,
  });

  factory EstadisticasEstablecimiento.fromJson(Map<String, dynamic> json) {
    return EstadisticasEstablecimiento(
      transaccionesHoy: json['transaccionesHoy'] ?? 0,
      transaccionesEsteMes: json['transaccionesEsteMes'] ?? 0,
      montoTotalMes: (json['montoTotalMes'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaccionesHoy': transaccionesHoy,
      'transaccionesEsteMes': transaccionesEsteMes,
      'montoTotalMes': montoTotalMes,
    };
  }
}
