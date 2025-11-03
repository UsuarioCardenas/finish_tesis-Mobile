import 'establecimiento.dart';

class User {
  final String id;
  final String dni;
  final String nombres;
  final String apellidos;
  final String email;
  final String? grado;
  final String rol;
  final Establecimiento? establecimiento;

  // Campos para compatibilidad con el código existente
  String get username => email.split('@').first;
  String get fullName => '$nombres $apellidos';
  String get rank => grado ?? '';
  String get department => '';

  User({
    required this.id,
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.email,
    this.grado,
    required this.rol,
    this.establecimiento,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] ?? '',
    dni: json['dni'] ?? '',
    nombres: json['nombres'] ?? '',
    apellidos: json['apellidos'] ?? '',
    email: json['email'] ?? '',
    grado: json['grado'],
    rol: json['rol'] ?? '',
    establecimiento: json['establecimiento'] != null
        ? Establecimiento.fromJson(json['establecimiento'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'dni': dni,
    'nombres': nombres,
    'apellidos': apellidos,
    'email': email,
    if (grado != null) 'grado': grado,
    'rol': rol,
    if (establecimiento != null) 'establecimiento': establecimiento!.toJson(),
  };
}
