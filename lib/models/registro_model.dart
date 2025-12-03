class Registro {
  final int? id;
  final String nombre;
  final String artista;
  final String genero;

  Registro({
    this.id,
    required this.nombre,
    required this.artista,
    required this.genero,
  });

  // Convertir objeto a mapa (para guardar en la base de datos)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'artista': artista,
      'genero': genero,
    };
  }

  // Convertir un mapa (de la base de datos) a objeto Registro
  factory Registro.fromMap(Map<String, dynamic> map) {
    return Registro(
      id: map['id'],
      nombre: map['nombre'],
      artista: map['artista'],
      genero: map['genero'],
    );
  }
}
