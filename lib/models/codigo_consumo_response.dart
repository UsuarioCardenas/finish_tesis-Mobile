class CodigoConsumoResponse {
  final bool success;
  final String message;
  final CodigoConsumoData? data;

  CodigoConsumoResponse({
    required this.success,
    required this.message,
    this.data,
  });

  // Getters de compatibilidad con código antiguo
  String? get codigo => data?.codigoConsumo;
  DateTime? get expiracion => data?.fechaExpiracion;

  factory CodigoConsumoResponse.fromJson(Map<String, dynamic> json) {
    return CodigoConsumoResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? CodigoConsumoData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class CodigoConsumoData {
  final String codigoConsumo;
  final DateTime fechaGeneracion;
  final DateTime fechaExpiracion;
  final int minutosValidez;
  final int segundosRestantes;
  final bool esCodigoReusado;
  final TicketInfo ticket;
  final UsuarioInfo usuario;
  final String instrucciones;

  CodigoConsumoData({
    required this.codigoConsumo,
    required this.fechaGeneracion,
    required this.fechaExpiracion,
    required this.minutosValidez,
    required this.segundosRestantes,
    required this.esCodigoReusado,
    required this.ticket,
    required this.usuario,
    required this.instrucciones,
  });

  factory CodigoConsumoData.fromJson(Map<String, dynamic> json) {
    return CodigoConsumoData(
      codigoConsumo: json['codigoConsumo'] ?? '',
      fechaGeneracion: json['fechaGeneracion'] != null
          ? DateTime.parse(json['fechaGeneracion'])
          : DateTime.now(),
      fechaExpiracion: json['fechaExpiracion'] != null
          ? DateTime.parse(json['fechaExpiracion'])
          : DateTime.now(),
      minutosValidez: json['minutosValidez'] ?? 5,
      segundosRestantes: json['segundosRestantes'] ?? 0,
      esCodigoReusado: json['esCodigoReusado'] ?? false,
      ticket: TicketInfo.fromJson(json['ticket'] ?? {}),
      usuario: UsuarioInfo.fromJson(json['usuario'] ?? {}),
      instrucciones: json['instrucciones'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'codigoConsumo': codigoConsumo,
    'fechaGeneracion': fechaGeneracion.toIso8601String(),
    'fechaExpiracion': fechaExpiracion.toIso8601String(),
    'minutosValidez': minutosValidez,
    'segundosRestantes': segundosRestantes,
    'esCodigoReusado': esCodigoReusado,
    'ticket': ticket.toJson(),
    'usuario': usuario.toJson(),
    'instrucciones': instrucciones,
  };
}

class TicketInfo {
  final int id;
  final String codigoTicket;
  final double valor;
  final DateTime fechaVencimiento;

  TicketInfo({
    required this.id,
    required this.codigoTicket,
    required this.valor,
    required this.fechaVencimiento,
  });

  factory TicketInfo.fromJson(Map<String, dynamic> json) {
    return TicketInfo(
      id: json['id'] ?? 0,
      codigoTicket: json['codigoTicket'] ?? '',
      valor: (json['valor'] ?? 0).toDouble(),
      fechaVencimiento: json['fechaVencimiento'] != null
          ? DateTime.parse(json['fechaVencimiento'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'codigoTicket': codigoTicket,
    'valor': valor,
    'fechaVencimiento': fechaVencimiento.toIso8601String(),
  };
}

class UsuarioInfo {
  final String nombres;
  final String apellidos;
  final String dni;
  final String grado;

  UsuarioInfo({
    required this.nombres,
    required this.apellidos,
    required this.dni,
    required this.grado,
  });

  factory UsuarioInfo.fromJson(Map<String, dynamic> json) {
    return UsuarioInfo(
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      dni: json['dni'] ?? '',
      grado: json['grado'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'nombres': nombres,
    'apellidos': apellidos,
    'dni': dni,
    'grado': grado,
  };
}
