import 'ticket.dart';

class MisTicketsResponse {
  final List<Ticket> activos;
  final List<Ticket> usados;
  final List<Ticket> expirados;
  final int totalActivos;
  final int totalUsados;
  final int totalExpirados;

  MisTicketsResponse({
    required this.activos,
    required this.usados,
    required this.expirados,
    required this.totalActivos,
    required this.totalUsados,
    required this.totalExpirados,
  });

  factory MisTicketsResponse.fromJson(Map<String, dynamic> json) {
    return MisTicketsResponse(
      activos: json['activos'] != null
          ? List<Ticket>.from(
              (json['activos'] as List).map((e) => Ticket.fromJson(e)),
            )
          : [],
      usados: json['usados'] != null
          ? List<Ticket>.from(
              (json['usados'] as List).map((e) => Ticket.fromJson(e)),
            )
          : [],
      expirados: json['expirados'] != null
          ? List<Ticket>.from(
              (json['expirados'] as List).map((e) => Ticket.fromJson(e)),
            )
          : [],
      totalActivos: json['totalActivos'] ?? 0,
      totalUsados: json['totalUsados'] ?? 0,
      totalExpirados: json['totalExpirados'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'activos': activos.map((e) => e.toJson()).toList(),
    'usados': usados.map((e) => e.toJson()).toList(),
    'expirados': expirados.map((e) => e.toJson()).toList(),
    'totalActivos': totalActivos,
    'totalUsados': totalUsados,
    'totalExpirados': totalExpirados,
  };
}
