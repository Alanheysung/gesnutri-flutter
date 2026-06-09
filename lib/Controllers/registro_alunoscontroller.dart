import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/registro_alunos_model.dart';
import 'package:flutter_control_estoque/services/registro_alunos_service.dart';

class RegistroAlunosController extends ChangeNotifier {
  final RegistroAlunosService service;

  RegistroAlunosController(this.service);

  List<RegistroAlunosModel> registros = [];
  bool isLoading = false;
  String? erro;

  // Listar registros de uma escola
  Future<void> carregarRegistros(String escolaId) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      registros = await service.listarPorEscola(escolaId);
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Salvar registro (cria ou atualiza)
  Future<bool> salvar({
    required String escolaId,
    required int mes,
    required int ano,
    required int quantidadeAlunos,
  }) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final registro = RegistroAlunosModel(
        id:               '',
        escolaId:         escolaId,
        mes:              mes,
        ano:              ano,
        quantidadeAlunos: quantidadeAlunos,
        createdAt:        DateTime.now(),
      );

      final salvo = await service.salvar(registro);

      // Atualiza na lista se já existe, senão adiciona
      final index = registros.indexWhere(
        (r) => r.mes == mes && r.ano == ano,
      );

      if (index != -1) {
        registros[index] = salvo;
      } else {
        registros.insert(0, salvo);
      }

      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Nome do mês formatado
  String nomeMes(int mes) {
    const meses = [
      '', 'Janeiro', 'Fevereiro', 'Março', 'Abril',
      'Maio', 'Junho', 'Julho', 'Agosto',
      'Setembro', 'Outubro', 'Novembro', 'Dezembro',
    ];
    return meses[mes];
  }
}