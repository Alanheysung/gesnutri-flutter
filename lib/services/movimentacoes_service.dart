import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/movimentacoes_model.dart';
import 'package:flutter_control_estoque/config/app_config.dart';

class MovimentacaoService {
  final ApiClient apiClient;

  MovimentacaoService(this.apiClient);

  // Listar movimentações da escola
  Future<List<MovimentacaoModel>> listarPorEscola() async {
    try {
      final response = await apiClient.dio.get(
        '/movimentacoes/escola/${AppConfig.escolaId}',
      );
      final data = response.data;

      if (data is Map<String, dynamic> && data['movimentacoes'] is List) {
        return (data['movimentacoes'] as List)
            .map((item) => MovimentacaoModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar movimentações.'
          : 'Erro ao listar movimentações.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL LISTAR: $e');
      throw Exception('Erro inesperado ao listar movimentações.');
    }
  }

  // Registrar nova movimentação
  Future<MovimentacaoModel> registrar(MovimentacaoModel movimentacao) async {
    try {
      final response = await apiClient.dio.post(
        '/movimentacoes',
        data: movimentacao.toJson(),
      );
      return MovimentacaoModel.fromJson(response.data['dados']['movimentacao']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao registrar movimentação.'
          : 'Erro ao registrar movimentação.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL REGISTRAR: $e');
      throw Exception('Erro inesperado ao registrar movimentação.');
    }
  }
}