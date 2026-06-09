class UsuarioModel {
  final String id;
  final String nome;
  final String email;  // ← adicionado
  final String tipo;
  final DateTime createdAt;

  UsuarioModel({
    required this.id,
    required this.nome,
    required this.email,  // ← adicionado
    required this.tipo,
    required this.createdAt,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      id:        json['id'].toString(),
      nome:      json['nome']?.toString() ?? '',
      email:     json['email']?.toString() ?? '',  // ← adicionado
      tipo:      json['tipo']?.toString() ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome':  nome,
      'email': email,  // ← adicionado
      'tipo':  tipo,
    };
  }
}