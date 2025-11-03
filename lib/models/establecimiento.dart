class Establecimiento {
  final int id;
  final String ruc;
  final String razonSocial;
  final String nombreComercial;

  Establecimiento({
    required this.id,
    required this.ruc,
    required this.razonSocial,
    required this.nombreComercial,
  });

  factory Establecimiento.fromJson(Map<String, dynamic> json) =>
      Establecimiento(
        id: json['id'],
        ruc: json['ruc'],
        razonSocial: json['razonSocial'],
        nombreComercial: json['nombreComercial'],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ruc': ruc,
    'razonSocial': razonSocial,
    'nombreComercial': nombreComercial,
  };
}
