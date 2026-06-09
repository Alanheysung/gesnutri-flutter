class ItemCompraModel {
  final String id;
  final String alimentoId;
  final String alimentoNome;
  final double quantidade;
  final double valorUnitario;

  ItemCompraModel({
    required this.id,
    required this.alimentoId,
    required this.alimentoNome,
    required this.quantidade,
    required this.valorUnitario,
  });

  factory ItemCompraModel.fromJson(Map<String, dynamic> json) {
    return ItemCompraModel(
      id: json['id'].toString(),
      alimentoId: json['alimento_id'].toString(),
      alimentoNome: json['alimento_nome']?.toString() ?? '',
      quantidade: double.tryParse(json['quantidade'].toString()) ?? 0.0,
      valorUnitario: double.tryParse(json['valor_unitario'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alimento_id': alimentoId,
      'quantidade': quantidade,
      'valor_unitario': valorUnitario,
    };
  }
}

class CompraModel {
  final String id;
  final String escolaNome;
  final String usuarioNome;
  final double valorTotal;
  final int mes;
  final int ano;
  final DateTime data;
  final List<ItemCompraModel> itens; // vazio na listagem, preenchido no detalhe

  CompraModel({
    required this.id,
    required this.escolaNome,
    required this.usuarioNome,
    required this.valorTotal,
    required this.mes,
    required this.ano,
    required this.data,
    this.itens = const [],
  });

  factory CompraModel.fromJson(Map<String, dynamic> json) {
    final data = DateTime.parse(json['data']);
    return CompraModel(
      id: json['id'].toString(),
      escolaNome: json['escola_nome']?.toString() ?? '',
      usuarioNome: json['usuario_nome']?.toString() ?? '',
      valorTotal: double.tryParse(json['valor_total'].toString()) ?? 0.0,
      mes: json['mes'] as int? ?? data.month,
      ano: json['ano'] as int? ?? data.year,
      data: data,
      itens: json['itens'] != null
          ? (json['itens'] as List)
              .map((i) => ItemCompraModel.fromJson(i as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
  Map<String, dynamic> toJson({
    required String escolaId,
    required String usuarioId,
    required List<ItemCompraModel> itens,
    required double valorRecebido,
  }) {
    return {
      'escola_id': escolaId,
      'usuario_id': usuarioId,
      'data': data.toIso8601String(),
      'valor_recebido': valorRecebido,
      'itens_compra': itens.map((i) => i.toJson()).toList(),
    };
  }
}
