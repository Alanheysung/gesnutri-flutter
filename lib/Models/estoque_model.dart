class EstoqueModel {
  final String id;
  final String escolaId;
  final String escolaNome;
  final String alimentoId;
  final String alimentoNome;
  final String categoria;       // vem de alimentos (JOIN)
  final String unidade;         // vem de alimentos (JOIN)
  final double quantidade;      // vem de estoque
  final double estoqueMinimo;   // vem de estoque
  final DateTime createdAt;

  EstoqueModel({
    required this.id,
    required this.escolaId,
    required this.escolaNome,
    required this.alimentoId,
    required this.alimentoNome,
    required this.categoria,
    required this.unidade,
    required this.quantidade,
    required this.estoqueMinimo,
    required this.createdAt,
  });

  factory EstoqueModel.fromJson(Map<String, dynamic> json) {
    return EstoqueModel(
      id:            json['id'].toString(),
      escolaId:      json['escola_id'].toString(),
      escolaNome:    json['escola_nome']?.toString() ?? '',
      alimentoId:    json['alimento_id'].toString(),
      alimentoNome:  json['alimento_nome']?.toString() ?? '',
      categoria:     json['categoria']?.toString() ?? '',
      unidade:       json['unidade']?.toString() ?? '',
      quantidade:    double.tryParse(json['quantidade'].toString()) ?? 0.0,
      estoqueMinimo: double.tryParse(json['estoque_minimo'].toString()) ?? 0.0,
      createdAt:     DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'escola_id':      escolaId,
      'alimento_id':    alimentoId,
      'quantidade':     quantidade,
      'estoque_minimo': estoqueMinimo,
    };
  }
}