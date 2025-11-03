import 'ticket.dart';

class HistoryEntry {
  final String fecha;
  final List<Ticket> tickets;

  // Campo para compatibilidad con código existente
  String get date => fecha;

  HistoryEntry({required this.fecha, required this.tickets});

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    fecha: json['fecha'] ?? json['date'] ?? '',
    tickets:
        (json['tickets'] as List?)
            ?.map((e) => Ticket.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
  );

  Map<String, dynamic> toJson() => {
    'fecha': fecha,
    'tickets': tickets.map((t) => t.toJson()).toList(),
  };
}

class HistorialResponse {
  final Map<String, List<HistoryEntry>> periodos;

  HistorialResponse({required this.periodos});

  factory HistorialResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, List<HistoryEntry>> result = {};

    json.forEach((key, value) {
      if (value is List) {
        result[key] = value
            .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    });

    return HistorialResponse(periodos: result);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = {};

    periodos.forEach((key, value) {
      result[key] = value.map((e) => e.toJson()).toList();
    });

    return result;
  }

  List<HistoryEntry> getEntriesForPeriod(String period) {
    return periodos[period] ?? [];
  }
}
