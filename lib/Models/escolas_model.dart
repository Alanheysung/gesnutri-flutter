class EscolaModel {
  final String id;
  final String nome;
  final String endereco;
  final DateTime createdAt;

  EscolaModel({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.createdAt,
  });

  factory EscolaModel.fromJson(Map<String, dynamic> json) {
    return EscolaModel(
      id:        json['id'].toString(),
      nome:      json['nome']?.toString() ?? '',
      endereco:  json['endereco']?.toString() ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome':     nome,
      'endereco': endereco,
    };
  }
}