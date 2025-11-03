class Ticket {
  final String id;
  final String fecha;
  final String codigo;
  final String valor;
  final String? fechaUso;
  final String? establecimientoNombre;
  final String? codigoConsumo;
  final bool? esExpirado;

  // Campos para compatibilidad con código existente
  String get date => fecha;
  String get code => codigo;
  String get value => 'S/ $valor';
  String? get usedAt => fechaUso;
  String? get place => establecimientoNombre;

  Ticket({
    required this.id,
    required this.fecha,
    required this.codigo,
    required this.valor,
    this.fechaUso,
    this.establecimientoNombre,
    this.codigoConsumo,
    this.esExpirado,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    id: json['id']?.toString() ?? '',
    fecha: json['fecha'] ?? json['date'] ?? '',
    codigo: json['codigo'] ?? json['code'] ?? '',
    valor:
        json['valor']?.toString() ??
        (json['value']?.toString() != null
            ? json['value'].toString().replaceAll('S/ ', '')
            : '0'),
    fechaUso: json['fechaUso'] ?? json['usedAt'] ?? json['usado'],
    establecimientoNombre: json['establecimientoNombre'] ?? json['place'],
    codigoConsumo: json['codigoConsumo'],
    esExpirado: json['esExpirado'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fecha': fecha,
    'codigo': codigo,
    'valor': valor,
    if (fechaUso != null) 'fechaUso': fechaUso,
    if (establecimientoNombre != null)
      'establecimientoNombre': establecimientoNombre,
    if (codigoConsumo != null) 'codigoConsumo': codigoConsumo,
    if (esExpirado != null) 'esExpirado': esExpirado,
  };
}
