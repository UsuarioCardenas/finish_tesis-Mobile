import 'package:finish_tesis/models/restaurante/establecimiento_info.dart';
import 'package:finish_tesis/models/restaurante/usuario_restaurante.dart';

class PerfilRestaurante {
  final UsuarioRestaurante usuario;
  final EstablecimientoInfo establecimiento;

  PerfilRestaurante({required this.usuario, required this.establecimiento});

  factory PerfilRestaurante.fromJson(Map<String, dynamic> json) {
    return PerfilRestaurante(
      usuario: UsuarioRestaurante.fromJson(json['usuario']),
      establecimiento: EstablecimientoInfo.fromJson(json['establecimiento']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuario': usuario.toJson(),
      'establecimiento': establecimiento.toJson(),
    };
  }
}
