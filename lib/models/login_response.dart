import 'login_data.dart';

class LoginResponse {
  final bool success;
  final String message;
  final LoginData? data;
  final List<String>? errors;

  LoginResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    success: json['success'],
    message: json['message'],
    data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    errors: json['errors'] != null ? List<String>.from(json['errors']) : null,
  );

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    if (data != null) 'data': data!.toJson(),
    if (errors != null) 'errors': errors,
  };
}
