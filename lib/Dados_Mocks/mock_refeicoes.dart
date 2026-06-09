import '../../Models/RefeicaoModel.dart';

DateTime _hojeComHora(int h, int m) =>
    DateTime.now().copyWith(hour: h, minute: m, second: 0, millisecond: 0, microsecond: 0);

final List<Refeicao> refeicoesMock = [
  Refeicao(
    nome: 'Café da manhã',
    descricao: 'Leite, pão e fruta',
    horario: _hojeComHora(7, 30),
  ),
  Refeicao(
    nome: 'Lanche da manhã',
    descricao: 'Bolo simples + suco',
    horario: _hojeComHora(9, 30),
  ),
  Refeicao(
    nome: 'Almoço',
    descricao: 'Arroz, feijão, frango e salada',
    horario: _hojeComHora(11, 30),
  ),
  Refeicao(
    nome: 'Lanche da tarde',
    descricao: 'Biscoito + leite',
    horario: _hojeComHora(15, 0),
  ),
];
