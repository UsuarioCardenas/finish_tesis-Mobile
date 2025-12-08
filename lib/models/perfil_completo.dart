class PerfilCompleto {
  final InformacionPersonal informacionPersonal;
  final UbicacionOrganizacional ubicacionOrganizacional;
  final ResumenTickets resumenTickets;
  final EstadoCuenta estadoCuenta;
  final ActividadReciente? actividadReciente;
  final String fechaConsulta;
  final String mesActual;
  final int diasActivosSistema;

  PerfilCompleto({
    required this.informacionPersonal,
    required this.ubicacionOrganizacional,
    required this.resumenTickets,
    required this.estadoCuenta,
    this.actividadReciente,
    required this.fechaConsulta,
    required this.mesActual,
    required this.diasActivosSistema,
  });

  factory PerfilCompleto.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return PerfilCompleto(
      informacionPersonal: InformacionPersonal.fromJson(
        data['informacionPersonal'] ?? {},
      ),
      ubicacionOrganizacional: UbicacionOrganizacional.fromJson(
        data['ubicacionOrganizacional'] ?? {},
      ),
      resumenTickets: ResumenTickets.fromJson(data['resumenTickets'] ?? {}),
      estadoCuenta: EstadoCuenta.fromJson(data['estadoCuenta'] ?? {}),
      actividadReciente: data['actividadReciente'] != null
          ? ActividadReciente.fromJson(data['actividadReciente'])
          : null,
      fechaConsulta: data['fechaConsulta'] ?? '',
      mesActual: data['mesActual'] ?? '',
      diasActivosSistema: data['diasActivosSistema'] ?? 0,
    );
  }
}

class InformacionPersonal {
  final String id;
  final String nombresCompletos;
  final String nombres;
  final String apellidos;
  final String dni;
  final String grado;
  final String email;
  final String? phoneNumber;
  final bool estaActivo;

  InformacionPersonal({
    required this.id,
    required this.nombresCompletos,
    required this.nombres,
    required this.apellidos,
    required this.dni,
    required this.grado,
    required this.email,
    this.phoneNumber,
    required this.estaActivo,
  });

  factory InformacionPersonal.fromJson(Map<String, dynamic> json) =>
      InformacionPersonal(
        id: json['id'] ?? '',
        nombresCompletos: json['nombresCompletos'] ?? '',
        nombres: json['nombres'] ?? '',
        apellidos: json['apellidos'] ?? '',
        dni: json['dni'] ?? '',
        grado: json['grado'] ?? '',
        email: json['email'] ?? '',
        phoneNumber: json['phoneNumber'],
        estaActivo: json['estaActivo'] ?? true,
      );
}

class UbicacionOrganizacional {
  final String area;
  final String areaCodigo;
  final String division;
  final String divisionCodigo;
  final String fechaAsignacionArea;
  final bool esResponsableArea;

  UbicacionOrganizacional({
    required this.area,
    required this.areaCodigo,
    required this.division,
    required this.divisionCodigo,
    required this.fechaAsignacionArea,
    required this.esResponsableArea,
  });

  factory UbicacionOrganizacional.fromJson(Map<String, dynamic> json) =>
      UbicacionOrganizacional(
        area: json['area'] ?? '',
        areaCodigo: json['areaCodigo'] ?? '',
        division: json['division'] ?? '',
        divisionCodigo: json['divisionCodigo'] ?? '',
        fechaAsignacionArea: json['fechaAsignacionArea'] ?? '',
        esResponsableArea: json['esResponsableArea'] ?? false,
      );
}

class ResumenTickets {
  final int ticketsActivos;
  final int ticketsUsadosEsteMes;
  final int totalTicketsUsados;
  final int totalTicketsAsignados;
  final double valorTicketsDisponibles;
  final double ahorroTotal;

  ResumenTickets({
    required this.ticketsActivos,
    required this.ticketsUsadosEsteMes,
    required this.totalTicketsUsados,
    required this.totalTicketsAsignados,
    required this.valorTicketsDisponibles,
    required this.ahorroTotal,
  });

  factory ResumenTickets.fromJson(Map<String, dynamic> json) => ResumenTickets(
    ticketsActivos: json['ticketsActivos'] ?? 0,
    ticketsUsadosEsteMes: json['ticketsUsadosEsteMes'] ?? 0,
    totalTicketsUsados: json['totalTicketsUsados'] ?? 0,
    totalTicketsAsignados: json['totalTicketsAsignados'] ?? 0,
    valorTicketsDisponibles: (json['valorTicketsDisponibles'] ?? 0).toDouble(),
    ahorroTotal: (json['ahorroTotal'] ?? 0).toDouble(),
  );
}

class EstadoCuenta {
  final String nombreTitular;
  final String activaDesde;
  final int ticketsDisponibles;
  final double saldoDisponible;
  final String? ultimoMovimiento;
  final String estadoCuentaTexto;

  EstadoCuenta({
    required this.nombreTitular,
    required this.activaDesde,
    required this.ticketsDisponibles,
    required this.saldoDisponible,
    this.ultimoMovimiento,
    required this.estadoCuentaTexto,
  });

  factory EstadoCuenta.fromJson(Map<String, dynamic> json) => EstadoCuenta(
    nombreTitular: json['nombreTitular'] ?? '',
    activaDesde: json['activaDesde'] ?? '',
    ticketsDisponibles: json['ticketsDisponibles'] ?? 0,
    saldoDisponible: (json['saldoDisponible'] ?? 0).toDouble(),
    ultimoMovimiento: json['ultimoMovimiento'],
    estadoCuentaTexto: json['estadoCuentaTexto'] ?? '',
  );
}

class ActividadReciente {
  final UltimoTicket? ultimoTicketUsado;
  final ProximoVencimiento? proximoVencimiento;
  final int ticketsUsadosUltimos7Dias;

  ActividadReciente({
    this.ultimoTicketUsado,
    this.proximoVencimiento,
    required this.ticketsUsadosUltimos7Dias,
  });

  factory ActividadReciente.fromJson(Map<String, dynamic> json) =>
      ActividadReciente(
        ultimoTicketUsado: json['ultimoTicketUsado'] != null
            ? UltimoTicket.fromJson(json['ultimoTicketUsado'])
            : null,
        proximoVencimiento: json['proximoVencimiento'] != null
            ? ProximoVencimiento.fromJson(json['proximoVencimiento'])
            : null,
        ticketsUsadosUltimos7Dias: json['ticketsUsadosUltimos7Dias'] ?? 0,
      );
}

class UltimoTicket {
  final String codigoTicket;
  final String fechaUso;
  final double valor;
  final int diasDesdeUso;

  UltimoTicket({
    required this.codigoTicket,
    required this.fechaUso,
    required this.valor,
    required this.diasDesdeUso,
  });

  factory UltimoTicket.fromJson(Map<String, dynamic> json) => UltimoTicket(
    codigoTicket: json['codigoTicket'] ?? '',
    fechaUso: json['fechaUso'] ?? '',
    valor: (json['valor'] ?? 0).toDouble(),
    diasDesdeUso: json['diasDesdeUso'] ?? 0,
  );
}

class ProximoVencimiento {
  final String codigoTicket;
  final String fechaVencimiento;
  final double valor;
  final int diasParaVencer;

  ProximoVencimiento({
    required this.codigoTicket,
    required this.fechaVencimiento,
    required this.valor,
    required this.diasParaVencer,
  });

  factory ProximoVencimiento.fromJson(Map<String, dynamic> json) =>
      ProximoVencimiento(
        codigoTicket: json['codigoTicket'] ?? '',
        fechaVencimiento: json['fechaVencimiento'] ?? '',
        valor: (json['valor'] ?? 0).toDouble(),
        diasParaVencer: json['diasParaVencer'] ?? 0,
      );
}
