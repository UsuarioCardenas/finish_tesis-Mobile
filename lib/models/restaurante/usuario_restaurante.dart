class UsuarioRestaurante {
  final String id;
  final String email;
  final String nombres;
  final String apellidos;
  final String dni;
  final String cargo;
  final String telefono;
  final bool estaActivo;
  final DateTime fechaIngreso;
  final List<String> roles;

  UsuarioRestaurante({
    required this.id,
    required this.email,
    required this.nombres,
    required this.apellidos,
    required this.dni,
    required this.cargo,
    required this.telefono,
    required this.estaActivo,
    required this.fechaIngreso,
    required this.roles,
  });

  String get fullName => '$nombres $apellidos';

  factory UsuarioRestaurante.fromJson(Map<String, dynamic> json) {
    return UsuarioRestaurante(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      dni: json['dni'] ?? '',
      cargo: json['cargo'] ?? '',
      telefono: json['telefono'] ?? '',
      estaActivo: json['estaActivo'] ?? true,
      fechaIngreso: json['fechaIngreso'] != null
          ? DateTime.parse(json['fechaIngreso'])
          : DateTime.now(),
      roles: json['roles'] != null
          ? List<String>.from(json['roles'])
          : ['Restaurante'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nombres': nombres,
      'apellidos': apellidos,
      'dni': dni,
      'cargo': cargo,
      'telefono': telefono,
      'estaActivo': estaActivo,
      'fechaIngreso': fechaIngreso.toIso8601String(),
      'roles': roles,
    };
  }
}
