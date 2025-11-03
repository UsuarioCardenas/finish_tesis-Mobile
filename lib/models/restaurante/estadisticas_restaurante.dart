class Periodo {
  final String inicio;
  final String fin;

  Periodo({required this.inicio, required this.fin});

  factory Periodo.fromJson(Map<String, dynamic> json) {
    return Periodo(inicio: json['inicio'] ?? '', fin: json['fin'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'inicio': inicio, 'fin': fin};
  }
}

class ResumenEstadisticas {
  final int totalTransacciones;
  final double montoTotal;
  final double promedioTransaccionesDiarias;

  ResumenEstadisticas({
    required this.totalTransacciones,
    required this.montoTotal,
    required this.promedioTransaccionesDiarias,
  });

  factory ResumenEstadisticas.fromJson(Map<String, dynamic> json) {
    return ResumenEstadisticas(
      totalTransacciones: json['totalTransacciones'] ?? 0,
      montoTotal: (json['montoTotal'] as num?)?.toDouble() ?? 0.0,
      promedioTransaccionesDiarias:
          (json['promedioTransaccionesDiarias'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalTransacciones': totalTransacciones,
      'montoTotal': montoTotal,
      'promedioTransaccionesDiarias': promedioTransaccionesDiarias,
    };
  }
}

class TipoTransaccion {
  final String tipo;
  final int cantidad;
  final double monto;

  TipoTransaccion({
    required this.tipo,
    required this.cantidad,
    required this.monto,
  });

  factory TipoTransaccion.fromJson(Map<String, dynamic> json) {
    return TipoTransaccion(
      tipo: json['tipo'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'tipo': tipo, 'cantidad': cantidad, 'monto': monto};
  }
}

class TransaccionesPorDia {
  final String fecha;
  final int cantidad;
  final double monto;

  TransaccionesPorDia({
    required this.fecha,
    required this.cantidad,
    required this.monto,
  });

  factory TransaccionesPorDia.fromJson(Map<String, dynamic> json) {
    return TransaccionesPorDia(
      fecha: json['fecha'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'fecha': fecha, 'cantidad': cantidad, 'monto': monto};
  }
}

class EstadisticasRestaurante {
  final Periodo periodo;
  final ResumenEstadisticas resumen;
  final List<TipoTransaccion> porTipo;
  final List<TransaccionesPorDia> transaccionesPorDia;

  EstadisticasRestaurante({
    required this.periodo,
    required this.resumen,
    required this.porTipo,
    required this.transaccionesPorDia,
  });

  factory EstadisticasRestaurante.fromJson(Map<String, dynamic> json) {
    return EstadisticasRestaurante(
      periodo: Periodo.fromJson(json['periodo'] ?? {}),
      resumen: ResumenEstadisticas.fromJson(json['resumen'] ?? {}),
      porTipo: json['porTipo'] != null
          ? List<TipoTransaccion>.from(
              json['porTipo'].map((x) => TipoTransaccion.fromJson(x)),
            )
          : [],
      transaccionesPorDia: json['transaccionesPorDia'] != null
          ? List<TransaccionesPorDia>.from(
              json['transaccionesPorDia'].map(
                (x) => TransaccionesPorDia.fromJson(x),
              ),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'periodo': periodo.toJson(),
      'resumen': resumen.toJson(),
      'porTipo': porTipo.map((e) => e.toJson()).toList(),
      'transaccionesPorDia': transaccionesPorDia
          .map((e) => e.toJson())
          .toList(),
    };
  }
}
