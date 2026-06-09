class AlimentosModel {
  final String id;
  final String nome;
  final String unidade;
  final String categoria;
  final DateTime createdAt;

  AlimentosModel({
    required this.id,
    required this.nome,
    required this.unidade,
    required this.categoria,
    required this.createdAt,
  });

  factory AlimentosModel.fromJson(Map<String, dynamic> json) {
    return AlimentosModel(
      id:        json['id'].toString(),
      nome:      json['nome']?.toString() ?? '',
      unidade:   json['unidade']?.toString() ?? '',
      categoria: json['categoria']?.toString() ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome':      nome,
      'unidade':   unidade,
      'categoria': categoria,
    };
  }
}
