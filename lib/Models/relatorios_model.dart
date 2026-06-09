class RelatorioCompraModel {
  final String id;
  final DateTime data;
  final double valorTotal;

  RelatorioCompraModel({
    required this.id,
    required this.data,
    required this.valorTotal,
  });

  factory RelatorioCompraModel.fromJson(Map<String, dynamic> json) {
    return RelatorioCompraModel(
      id:         json['id'].toString(),
      data:       DateTime.parse(json['data']),
      valorTotal: double.tryParse(json['valor_total'].toString()) ?? 0.0,
    );
  }
}

class RelatorioModel {
  final String escolaId;
  final String escolaNome;
  final int mes;
  final int ano;
  final double valorRecebido;
  final double valorGasto;
  final double saldo;
  final int totalCompras;
  final List<RelatorioCompraModel> compras;

  RelatorioModel({
    required this.escolaId,
    required this.escolaNome,
    required this.mes,
    required this.ano,
    required this.valorRecebido,
    required this.valorGasto,
    required this.saldo,
    required this.totalCompras,
    required this.compras,
  });

  factory RelatorioModel.fromJson(Map<String, dynamic> json) {
    return RelatorioModel(
      escolaId:      json['escola_id'].toString(),
      escolaNome:    json['escola_nome']?.toString() ?? '',
      mes:           json['mes'] as int,
      ano:           json['ano'] as int,
      valorRecebido: (json['valor_recebido'] as num).toDouble(),
      valorGasto:    (json['valor_gasto'] as num).toDouble(),
      saldo:         (json['saldo'] as num).toDouble(),
      totalCompras:  json['total_compras'] as int,
      compras: (json['compras'] as List)
          .map((c) => RelatorioCompraModel.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}