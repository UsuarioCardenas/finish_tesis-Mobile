class CambiarPasswordRequest {
  final String passwordActual;
  final String passwordNueva;
  final String confirmarPassword;

  CambiarPasswordRequest({
    required this.passwordActual,
    required this.passwordNueva,
    required this.confirmarPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'passwordActual': passwordActual,
      'passwordNueva': passwordNueva,
      'confirmarPassword': confirmarPassword,
    };
  }
}

class CambiarPasswordResponse {
  final String mensaje;
  final String nota;

  CambiarPasswordResponse({required this.mensaje, required this.nota});

  factory CambiarPasswordResponse.fromJson(Map<String, dynamic> json) {
    return CambiarPasswordResponse(
      mensaje: json['mensaje'] ?? '',
      nota: json['nota'] ?? '',
    );
  }
}
