class CodigoConsumoResponse {
  final bool success;
  final String message;
  final String? codigo;
  final DateTime? expiracion;

  CodigoConsumoResponse({
    required this.success,
    required this.message,
    this.codigo,
    this.expiracion,
  });

  factory CodigoConsumoResponse.fromJson(Map<String, dynamic> json) {
    return CodigoConsumoResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      codigo: json['codigo'],
      expiracion: json['expiracion'] != null
          ? DateTime.parse(json['expiracion'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    if (codigo != null) 'codigo': codigo,
    if (expiracion != null) 'expiracion': expiracion!.toIso8601String(),
  };
}
