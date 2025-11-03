import 'user.dart';
import 'stats.dart';
import 'establecimiento.dart';

class PerfilCompleto {
  final User usuario;
  final Stats estadisticas;
  final List<String>? roles;
  final Establecimiento? establecimiento;

  PerfilCompleto({
    required this.usuario,
    required this.estadisticas,
    this.roles,
    this.establecimiento,
  });

  factory PerfilCompleto.fromJson(Map<String, dynamic> json) {
    return PerfilCompleto(
      usuario: User.fromJson(json['usuario'] ?? {}),
      estadisticas: Stats.fromJson(json['estadisticas'] ?? {}),
      roles: json['roles'] != null ? List<String>.from(json['roles']) : null,
      establecimiento: json['establecimiento'] != null
          ? Establecimiento.fromJson(json['establecimiento'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'usuario': usuario.toJson(),
    'estadisticas': estadisticas.toJson(),
    if (roles != null) 'roles': roles,
    if (establecimiento != null) 'establecimiento': establecimiento!.toJson(),
  };
}
