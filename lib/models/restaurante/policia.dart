class Policia {
  final String dni;
  final String nombres;
  final String apellidos;
  final String grado;

  Policia({
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.grado,
  });

  String get nombreCompleto => '$nombres $apellidos';

  factory Policia.fromJson(Map<String, dynamic> json) {
    return Policia(
      dni: json['dni'] ?? '',
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      grado: json['grado'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dni': dni,
      'nombres': nombres,
      'apellidos': apellidos,
      'grado': grado,
    };
  }
}
