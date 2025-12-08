class Ticket {
  final int id;
  final String codigoTicket;
  final double valor;
  final String valorFormateado;
  final String estado;
  final String estadoOriginal;
  final String estadoColor;
  final String mensajeEstado;
  final String iconoEstado;
  final String fechaAsignacion;
  final String fechaVencimiento;
  final String? fechaUso;
  final int diasParaVencer;
  final int diasDesdeAsignacion;
  final String area;
  final String? establecimientoNombre;
  final String? establecimientoDireccion;
  final String? codigoConsumo;
  final String? fechaGeneracionCodigo;
  final int? minutosValidezCodigo;

  // Campos para compatibilidad con código existente
  String get fecha => fechaAsignacion;
  String get codigo => codigoTicket;
  String get value => valorFormateado;
  String? get usedAt => fechaUso;
  String? get place => establecimientoNombre;
  bool get esExpirado =>
      estadoOriginal.toLowerCase() == 'expirado' ||
      estadoOriginal.toLowerCase() == 'vencido';
  String get date => fechaAsignacion;
  String get code => codigoTicket;

  Ticket({
    required this.id,
    required this.codigoTicket,
    required this.valor,
    required this.valorFormateado,
    required this.estado,
    required this.estadoOriginal,
    required this.estadoColor,
    required this.mensajeEstado,
    required this.iconoEstado,
    required this.fechaAsignacion,
    required this.fechaVencimiento,
    this.fechaUso,
    required this.diasParaVencer,
    required this.diasDesdeAsignacion,
    required this.area,
    this.establecimientoNombre,
    this.establecimientoDireccion,
    this.codigoConsumo,
    this.fechaGeneracionCodigo,
    this.minutosValidezCodigo,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    id: json['id'] ?? 0,
    codigoTicket: json['codigoTicket'] ?? json['codigo'] ?? '',
    valor: (json['valor'] ?? 0).toDouble(),
    valorFormateado: json['valorFormateado'] ?? 'S/ 0.00',
    estado: json['estado'] ?? 'Desconocido',
    estadoOriginal: json['estadoOriginal'] ?? '',
    estadoColor: json['estadoColor'] ?? 'gray',
    mensajeEstado: json['mensajeEstado'] ?? '',
    iconoEstado: json['iconoEstado'] ?? 'info',
    fechaAsignacion: json['fechaAsignacion'] ?? json['fecha'] ?? '',
    fechaVencimiento: json['fechaVencimiento'] ?? '',
    fechaUso: json['fechaUso'] ?? json['usedAt'],
    diasParaVencer: json['diasParaVencer'] ?? 0,
    diasDesdeAsignacion: json['diasDesdeAsignacion'] ?? 0,
    area: json['area'] ?? '',
    establecimientoNombre: json['establecimientoNombre'] ?? json['place'],
    establecimientoDireccion: json['establecimientoDireccion'],
    codigoConsumo: json['codigoConsumo'],
    fechaGeneracionCodigo: json['fechaGeneracionCodigo'],
    minutosValidezCodigo: json['minutosValidezCodigo'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'codigoTicket': codigoTicket,
    'valor': valor,
    'valorFormateado': valorFormateado,
    'estado': estado,
    'estadoOriginal': estadoOriginal,
    'estadoColor': estadoColor,
    'mensajeEstado': mensajeEstado,
    'iconoEstado': iconoEstado,
    'fechaAsignacion': fechaAsignacion,
    'fechaVencimiento': fechaVencimiento,
    if (fechaUso != null) 'fechaUso': fechaUso,
    'diasParaVencer': diasParaVencer,
    'diasDesdeAsignacion': diasDesdeAsignacion,
    'area': area,
    if (establecimientoNombre != null)
      'establecimientoNombre': establecimientoNombre,
    if (establecimientoDireccion != null)
      'establecimientoDireccion': establecimientoDireccion,
    if (codigoConsumo != null) 'codigoConsumo': codigoConsumo,
    if (fechaGeneracionCodigo != null)
      'fechaGeneracionCodigo': fechaGeneracionCodigo,
    if (minutosValidezCodigo != null)
      'minutosValidezCodigo': minutosValidezCodigo,
  };
}
