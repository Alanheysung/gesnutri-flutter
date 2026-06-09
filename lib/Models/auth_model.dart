class AuthModel {
  final String token;
  final String id;
  final String nome;
  final String email;
  final String tipo;
  final String escolaId;

  AuthModel({
    required this.token,
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
    required this.escolaId,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final usuario = json['usuario'] as Map<String, dynamic>;
    return AuthModel(
      token:    json['token'].toString(),
      id:       usuario['id'].toString(),
      nome:     usuario['nome'].toString(),
      email:    usuario['email'].toString(),
      tipo:     usuario['tipo'].toString(),
      escolaId: usuario['escolaId']?.toString() ?? '',
    );
  }
}