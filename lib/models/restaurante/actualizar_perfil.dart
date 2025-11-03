class ActualizarPerfilRequest {
  final String nombres;
  final String apellidos;
  final String telefono;
  final String cargo;

  ActualizarPerfilRequest({
    required this.nombres,
    required this.apellidos,
    required this.telefono,
    required this.cargo,
  });

  Map<String, dynamic> toJson() {
    return {
      'nombres': nombres,
      'apellidos': apellidos,
      'telefono': telefono,
      'cargo': cargo,
    };
  }
}

class ActualizarPerfilResponse {
  final String mensaje;
  final Map<String, dynamic> usuario;

  ActualizarPerfilResponse({required this.mensaje, required this.usuario});

  factory ActualizarPerfilResponse.fromJson(Map<String, dynamic> json) {
    return ActualizarPerfilResponse(
      mensaje: json['mensaje'] ?? '',
      usuario: json['usuario'] ?? {},
    );
  }
}
