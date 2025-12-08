class ValidacionCompletaResponse {
  // Caso 1: Requiere confirmación de DNI
  final bool? requiereConfirmacion;
  final DuenoTicketInfo? duenoTicket;
  final String? instrucciones;

  // Caso 2: Transacción registrada exitosamente
  final bool? transaccionRegistrada;
  final TransaccionInfo? transaccion;
  final PoliciaInfo? policia;

  // Comunes a ambos casos
  final String mensaje;
  final TicketConsumo ticket;

  ValidacionCompletaResponse({
    this.requiereConfirmacion,
    this.duenoTicket,
    this.instrucciones,
    this.transaccionRegistrada,
    this.transaccion,
    this.policia,
    required this.mensaje,
    required this.ticket,
  });

  // Helpers para identificar el tipo de respuesta
  bool get esConfirmacion => requiereConfirmacion == true;
  bool get esTransaccionExitosa => transaccionRegistrada == true;

  factory ValidacionCompletaResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 Parseando ValidacionCompletaResponse: $json');

    try {
      final requiereConf = json['requiereConfirmacion'] as bool?;
      final transaccionReg = json['transaccionRegistrada'] as bool?;

      print(
        '📋 Tipo de respuesta: requiereConfirmacion=$requiereConf, transaccionRegistrada=$transaccionReg',
      );

      return ValidacionCompletaResponse(
        // Caso 1: Confirmación
        requiereConfirmacion: requiereConf,
        duenoTicket: json['duenoTicket'] != null
            ? DuenoTicketInfo.fromJson(json['duenoTicket'])
            : null,
        instrucciones: json['instrucciones'] as String?,

        // Caso 2: Transacción exitosa
        transaccionRegistrada: transaccionReg,
        transaccion: json['transaccion'] != null
            ? TransaccionInfo.fromJson(json['transaccion'])
            : null,
        policia: json['policia'] != null
            ? PoliciaInfo.fromJson(json['policia'])
            : null,

        // Comunes
        mensaje: json['mensaje'] ?? '',
        ticket: TicketConsumo.fromJson(json['ticket'] ?? {}),
      );
    } catch (e, stackTrace) {
      print('❌ Error parseando ValidacionCompletaResponse: $e');
      print('📦 JSON recibido: $json');
      print('🔍 StackTrace: $stackTrace');
      rethrow;
    }
  }
}

// Información del dueño del ticket (Caso 1: Confirmación)
class DuenoTicketInfo {
  final String dni;
  final String nombres;
  final String apellidos;
  final String nombresCompletos;
  final String grado;

  DuenoTicketInfo({
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.nombresCompletos,
    required this.grado,
  });

  factory DuenoTicketInfo.fromJson(Map<String, dynamic> json) {
    print('🔍 Parseando DuenoTicketInfo: $json');
    return DuenoTicketInfo(
      dni: json['dni'] ?? '',
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      nombresCompletos: json['nombresCompletos'] ?? '',
      grado: json['grado'] ?? '',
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
    print('🔍 Parseando TransaccionInfo: $json');

    try {
      return TransaccionInfo(
        id: json['id'] ?? 0,
        numeroComprobante: json['numeroComprobante'] ?? '',
        monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
        fechaTransaccion: json['fechaTransaccion'] != null
            ? DateTime.parse(json['fechaTransaccion'])
            : DateTime.now(),
      );
    } catch (e) {
      print('❌ Error parseando TransaccionInfo: $e');
      rethrow;
    }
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
    print('🔍 Parseando TicketConsumo: $json');

    try {
      return TicketConsumo(
        codigo: json['codigo'] ?? '',
        valor: (json['valor'] as num?)?.toDouble() ?? 0.0,
        estado: json['estado'] ?? '',
      );
    } catch (e) {
      print('❌ Error parseando TicketConsumo: $e');
      rethrow;
    }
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
    print('🔍 Parseando PoliciaInfo: $json');

    try {
      return PoliciaInfo(
        dni: json['dni'] ?? '',
        nombres: json['nombres'] ?? '',
        apellidos: json['apellidos'] ?? '',
        nombresCompletos: json['nombresCompletos'] ?? '',
        grado: json['grado'] ?? '',
      );
    } catch (e) {
      print('❌ Error parseando PoliciaInfo: $e');
      rethrow;
    }
  }
}
