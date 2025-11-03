class PreValidacionResponse {
  final bool requiereConfirmacion;
  final String mensaje;
  final DuenoTicket duenoTicket;
  final TicketInfo ticket;
  final String instrucciones;

  PreValidacionResponse({
    required this.requiereConfirmacion,
    required this.mensaje,
    required this.duenoTicket,
    required this.ticket,
    required this.instrucciones,
  });

  factory PreValidacionResponse.fromJson(Map<String, dynamic> json) {
    return PreValidacionResponse(
      requiereConfirmacion: json['requiereConfirmacion'],
      mensaje: json['mensaje'],
      duenoTicket: DuenoTicket.fromJson(json['duenoTicket']),
      ticket: TicketInfo.fromJson(json['ticket']),
      instrucciones: json['instrucciones'],
    );
  }
}

class DuenoTicket {
  final String dni;
  final String nombres;
  final String apellidos;
  final String nombresCompletos;
  final String grado;

  DuenoTicket({
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.nombresCompletos,
    required this.grado,
  });

  factory DuenoTicket.fromJson(Map<String, dynamic> json) {
    return DuenoTicket(
      dni: json['dni'],
      nombres: json['nombres'],
      apellidos: json['apellidos'],
      nombresCompletos: json['nombresCompletos'],
      grado: json['grado'],
    );
  }
}

class TicketInfo {
  final String codigo;
  final double valor;

  TicketInfo({required this.codigo, required this.valor});

  factory TicketInfo.fromJson(Map<String, dynamic> json) {
    return TicketInfo(
      codigo: json['codigo'],
      valor: (json['valor'] as num).toDouble(),
    );
  }
}
