import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/relatorios_model.dart';
import 'package:flutter_control_estoque/config/app_config.dart';

class RelatorioService {
  final ApiClient apiClient;

  RelatorioService(this.apiClient);

  Future<RelatorioModel> buscarMensal({
    required int mes,
    required int ano,
  }) async {
    try {
      final response = await apiClient.dio.get(
        '/relatorios/mensal',
        queryParameters: {
          'escola_id': AppConfig.escolaId,
          'mes':       mes,
          'ano':       ano,
        },
      );

      return RelatorioModel.fromJson(response.data['relatorio']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao buscar relatório.'
          : 'Erro ao buscar relatório.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL RELATORIO: $e');
      throw Exception('Erro inesperado ao buscar relatório.');
    }
  }
}