class ValidacionCompletaResponse {
  final bool transaccionRegistrada;
  final String mensaje;
  final TransaccionInfo transaccion;
  final TicketConsumo ticket;
  final PoliciaInfo policia;

  ValidacionCompletaResponse({
    required this.transaccionRegistrada,
    required this.mensaje,
    required this.transaccion,
    required this.ticket,
    required this.policia,
  });

  factory ValidacionCompletaResponse.fromJson(Map<String, dynamic> json) {
    return ValidacionCompletaResponse(
      transaccionRegistrada: json['transaccionRegistrada'],
      mensaje: json['mensaje'],
      transaccion: TransaccionInfo.fromJson(json['transaccion']),
      ticket: TicketConsumo.fromJson(json['ticket']),
      policia: PoliciaInfo.fromJson(json['policia']),
    );
  }
}

class TransaccionInfo {
  final int id;
  final String numeroComprobante;
  final double monto;
  final DateTime fechaTransaccion;

  TransaccionInfo({
    required this.id,
    required this.numeroComprobante,
    required this.monto,
    required this.fechaTransaccion,
  });

  factory TransaccionInfo.fromJson(Map<String, dynamic> json) {
    return TransaccionInfo(
      id: json['id'],
      numeroComprobante: json['numeroComprobante'],
      monto: (json['monto'] as num).toDouble(),
      fechaTransaccion: DateTime.parse(json['fechaTransaccion']),
    );
  }
}

class TicketConsumo {
  final String codigo;
  final double valor;
  final String estado;

  TicketConsumo({
    required this.codigo,
    required this.valor,
    required this.estado,
  });

  factory TicketConsumo.fromJson(Map<String, dynamic> json) {
    return TicketConsumo(
      codigo: json['codigo'],
      valor: (json['valor'] as num).toDouble(),
      estado: json['estado'],
    );
  }
}

class PoliciaInfo {
  final String dni;
  final String nombres;
  final String apellidos;
  final String nombresCompletos;
  final String grado;

  PoliciaInfo({
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.nombresCompletos,
    required this.grado,
  });

  factory PoliciaInfo.fromJson(Map<String, dynamic> json) {
    return PoliciaInfo(
      dni: json['dni'],
      nombres: json['nombres'],
      apellidos: json['apellidos'],
      nombresCompletos: json['nombresCompletos'],
      grado: json['grado'],
    );
  }
}
