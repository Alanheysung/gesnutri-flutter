class MovimentacaoModel {
  final String id;
  final String tipo;           // 'entrada' ou 'saida'
  final String escolaId;
  final String escolaNome;
  final String alimentoId;
  final String alimentoNome;
  final String categoria;
  final String unidade;
  final double quantidade;
  final DateTime data;
  final String usuarioId;
  final String usuarioNome;
  final String? compraId;      // nullable — saída não tem compra
  final DateTime createdAt;

  MovimentacaoModel({
    required this.id,
    required this.tipo,
    required this.escolaId,
    required this.escolaNome,
    required this.alimentoId,
    required this.alimentoNome,
    required this.categoria,
    required this.unidade,
    required this.quantidade,
    required this.data,
    required this.usuarioId,
    required this.usuarioNome,
    this.compraId,
    required this.createdAt,
  });

  factory MovimentacaoModel.fromJson(Map<String, dynamic> json) {
    return MovimentacaoModel(
      id:           json['id'].toString(),
      tipo:         json['tipo'].toString(),
      escolaId:     json['escola_id'].toString(),
      escolaNome:   json['escola_nome']?.toString() ?? '',
      alimentoId:   json['alimento_id'].toString(),
      alimentoNome: json['alimento_nome']?.toString() ?? '',
      categoria:    json['categoria']?.toString() ?? '',
      unidade:      json['unidade']?.toString() ?? '',
      quantidade:   double.tryParse(json['quantidade'].toString()) ?? 0.0,
      data:         DateTime.parse(json['data']),
      usuarioId:    json['usuario_id'].toString(),
      usuarioNome:  json['usuario_nome']?.toString() ?? '',
      compraId:     json['compra_id']?.toString(),
      createdAt:    DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo':        tipo,
      'escola_id':   escolaId,
      'alimento_id': alimentoId,
      'quantidade':  quantidade,
      'data':        data.toIso8601String(),
      'usuario_id':  usuarioId,
      'compra_id':   compraId,
    };
  }
}