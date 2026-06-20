class Receita {
  final int? id;
  final String titulo;
  final String ingredientes;
  final String modoPreparo;
  final String categoria;
  final int tempoPreparo;
  final int usuarioId;

  Receita({
    this.id,
    required this.titulo,
    required this.ingredientes,
    required this.modoPreparo,
    required this.categoria,
    required this.tempoPreparo,
    required this.usuarioId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'ingredientes': ingredientes,
      'modo_preparo': modoPreparo,
      'categoria': categoria,
      'tempo_preparo': tempoPreparo,
      'usuario_id': usuarioId,
    };
  }

  factory Receita.fromMap(Map<String, dynamic> map) {
    return Receita(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      ingredientes: map['ingredientes'] as String,
      modoPreparo: map['modo_preparo'] as String,
      categoria: map['categoria'] as String,
      tempoPreparo: map['tempo_preparo'] as int,
      usuarioId: map['usuario_id'] as int,
    );
  }
}
