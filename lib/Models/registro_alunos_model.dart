class RegistroAlunosModel {
  final String id;
  final String escolaId;
  final int mes;
  final int ano;
  final int quantidadeAlunos;
  final DateTime createdAt;

  RegistroAlunosModel({
    required this.id,
    required this.escolaId,
    required this.mes,
    required this.ano,
    required this.quantidadeAlunos,
    required this.createdAt,
  });

  factory RegistroAlunosModel.fromJson(Map<String, dynamic> json) {
    return RegistroAlunosModel(
      id:                json['id'].toString(),
      escolaId:          json['escola_id'].toString(),
      mes:               json['mes'] as int,
      ano:               json['ano'] as int,
      quantidadeAlunos:  json['quantidade_alunos'] as int,
      createdAt:         DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'escola_id':          escolaId,
      'mes':                mes,
      'ano':                ano,
      'quantidade_alunos':  quantidadeAlunos,
    };
  }
}