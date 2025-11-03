import 'user.dart';

class LoginData {
  final String token;
  final DateTime expiration;
  final String tipoUsuario;
  final User user;

  LoginData({
    required this.token,
    required this.expiration,
    required this.tipoUsuario,
    required this.user,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
    token: json['token'],
    expiration: DateTime.parse(json['expiration']),
    tipoUsuario: json['tipoUsuario'],
    user: User.fromJson(json['user']),
  );

  Map<String, dynamic> toJson() => {
    'token': token,
    'expiration': expiration.toIso8601String(),
    'tipoUsuario': tipoUsuario,
    'user': user.toJson(),
  };
}
