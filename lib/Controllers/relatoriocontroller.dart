import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/relatorios_model.dart';
import 'package:flutter_control_estoque/services/relatorios_service.dart';

class RelatorioController extends ChangeNotifier {
  final RelatorioService service;

  RelatorioController(this.service);

  RelatorioModel? relatorio;
  bool isLoading = false;
  String? erro;

  // Mês e ano selecionados — inicia no mês atual
  int mesSelecionado = DateTime.now().month;
  int anoSelecionado = DateTime.now().year;

  Future<void> buscarRelatorio() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      relatorio = await service.buscarMensal(
        mes: mesSelecionado,
        ano: anoSelecionado,
      );
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      relatorio = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Navegar para o mês anterior
  Future<void> mesAnterior() async {
    if (mesSelecionado == 1) {
      mesSelecionado = 12;
      anoSelecionado--;
    } else {
      mesSelecionado--;
    }
    await buscarRelatorio();
  }

  // Navegar para o próximo mês
  Future<void> proximoMes() async {
    final agora = DateTime.now();
    if (anoSelecionado == agora.year && mesSelecionado == agora.month) return;

    if (mesSelecionado == 12) {
      mesSelecionado = 1;
      anoSelecionado++;
    } else {
      mesSelecionado++;
    }
    await buscarRelatorio();
  }

  // Percentual gasto do orçamento
  double get percentualGasto {
    if (relatorio == null || relatorio!.valorRecebido == 0) return 0;
    return (relatorio!.valorGasto / relatorio!.valorRecebido).clamp(0.0, 1.0);
  }

  String get mesAnoFormatado {
    const meses = [
      '', 'Janeiro', 'Fevereiro', 'Março', 'Abril',
      'Maio', 'Junho', 'Julho', 'Agosto',
      'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    return '${meses[mesSelecionado]} / $anoSelecionado';
  }
}