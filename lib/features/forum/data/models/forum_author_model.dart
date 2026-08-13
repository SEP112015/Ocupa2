class ForumAuthorModel {
  const ForumAuthorModel({required this.id, required this.nombre});

  final String id;
  final String nombre;

  factory ForumAuthorModel.fromJson(Map<String, dynamic>? json) {
    final data = json ?? const <String, dynamic>{};

    return ForumAuthorModel(
      id: data['id']?.toString().trim() ?? '',
      nombre: data['nombre']?.toString().trim() ?? 'Usuario',
    );
  }
}
