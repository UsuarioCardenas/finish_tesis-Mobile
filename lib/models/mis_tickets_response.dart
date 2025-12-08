import 'ticket.dart';

class MisTicketsResponse {
  final List<Ticket> tickets;
  final ResumenActivos? resumenActivos;
  final Contadores contadores;

  // Propiedades de conveniencia para filtrar tickets por estado
  List<Ticket> get activos {
    final result = tickets
        .where(
          (t) =>
              t.estadoOriginal.toLowerCase() == 'disponible' ||
              t.estadoOriginal.toLowerCase() == 'activo',
        )
        .toList();
    return result;
  }

  List<Ticket> get usados {
    final result = tickets
        .where(
          (t) =>
              t.estadoOriginal.toLowerCase() == 'usado' ||
              t.estadoOriginal.toLowerCase() == 'utilizado',
        )
        .toList();
    return result;
  }

  List<Ticket> get expirados {
    final result = tickets
        .where(
          (t) =>
              t.estadoOriginal.toLowerCase() == 'expirado' ||
              t.estadoOriginal.toLowerCase() == 'vencido',
        )
        .toList();
    return result;
  }

  int get totalActivos => contadores.activos;
  int get totalUsados => contadores.usados;
  int get totalExpirados => contadores.expirados;

  MisTicketsResponse({
    required this.tickets,
    this.resumenActivos,
    required this.contadores,
  });

  factory MisTicketsResponse.fromJson(Map<String, dynamic> json) {
    return MisTicketsResponse(
      tickets: json['tickets'] != null
          ? List<Ticket>.from(
              (json['tickets'] as List).map((e) => Ticket.fromJson(e)),
            )
          : [],
      resumenActivos: json['resumenActivos'] != null
          ? ResumenActivos.fromJson(json['resumenActivos'])
          : null,
      contadores: json['contadores'] != null
          ? Contadores.fromJson(json['contadores'])
          : Contadores(todos: 0, activos: 0, usados: 0, expirados: 0),
    );
  }

  Map<String, dynamic> toJson() => {
    'tickets': tickets.map((e) => e.toJson()).toList(),
    'resumenActivos': resumenActivos?.toJson(),
    'contadores': contadores.toJson(),
  };
}

class ResumenActivos {
  final int cantidadActivos;
  final double valorTotal;
  final double promedioValor;
  final String? proximoAVencer;
  final int? diasParaVencerProximo;

  ResumenActivos({
    required this.cantidadActivos,
    required this.valorTotal,
    required this.promedioValor,
    this.proximoAVencer,
    this.diasParaVencerProximo,
  });

  factory ResumenActivos.fromJson(Map<String, dynamic> json) {
    return ResumenActivos(
      cantidadActivos: json['cantidadActivos'] ?? 0,
      valorTotal: (json['valorTotal'] ?? 0).toDouble(),
      promedioValor: (json['promedioValor'] ?? 0).toDouble(),
      proximoAVencer: json['proximoAVencer'],
      diasParaVencerProximo: json['diasParaVencerProximo'],
    );
  }

  Map<String, dynamic> toJson() => {
    'cantidadActivos': cantidadActivos,
    'valorTotal': valorTotal,
    'promedioValor': promedioValor,
    'proximoAVencer': proximoAVencer,
    'diasParaVencerProximo': diasParaVencerProximo,
  };
}

class Contadores {
  final int todos;
  final int activos;
  final int usados;
  final int expirados;

  Contadores({
    required this.todos,
    required this.activos,
    required this.usados,
    required this.expirados,
  });

  factory Contadores.fromJson(Map<String, dynamic> json) {
    return Contadores(
      todos: json['todos'] ?? 0,
      activos: json['activos'] ?? 0,
      usados: json['usados'] ?? 0,
      expirados: json['expirados'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'todos': todos,
    'activos': activos,
    'usados': usados,
    'expirados': expirados,
  };
}
