import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/compras_model.dart';
import 'package:flutter_control_estoque/config/app_config.dart';

class CompraService {
  final ApiClient apiClient;

  CompraService(this.apiClient);

  // Listar compras da escola
  Future<List<CompraModel>> listarPorEscola() async {
    try {
      final response = await apiClient.dio.get(
        '/compras',
        queryParameters: {'escola_id': AppConfig.escolaId},
      );
      final data = response.data;

      if (data is Map<String, dynamic> && data['compras'] is List) {
        return (data['compras'] as List)
            .map((item) => CompraModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar compras.'
          : 'Erro ao listar compras.';
      throw Exception(mensagem);
    } catch (e) {
      print('ERRO REAL LISTAR COMPRAS: $e');
      throw Exception('Erro inesperado ao listar compras.');
    }
  }

  // Buscar compra por ID (com itens)
  Future<CompraModel> buscarPorId(String id) async {
    try {
      final response = await apiClient.dio.get('/compras/$id');
      return CompraModel.fromJson(response.data['compra']);
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao buscar compra.'
          : 'Erro ao buscar compra.';
      throw Exception(mensagem);
    } catch (e) {
      print('ERRO REAL BUSCAR COMPRA: $e');
      throw Exception('Erro inesperado ao buscar compra.');
    }
  }

  // Registrar nova compra
  Future<CompraModel> criar({
    required DateTime data,
    required double valorRecebido,
    required List<ItemCompraModel> itens,
  }) async {
    try {
      final body = {
        'escola_id': AppConfig.escolaId,
        'usuario_id': AppConfig.usuarioId,
        'data': data.toIso8601String(),
        'valor_recebido': valorRecebido,
        'itens_compra': itens.map((i) => i.toJson()).toList(),
      };

      final response = await apiClient.dio.post('/compras', data: body);
      return CompraModel.fromJson(response.data['compra']);
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao registrar compra.'
          : 'Erro ao registrar compra.';
      throw Exception(mensagem);
    } catch (e) {
      print('ERRO REAL CRIAR COMPRA: $e');
      throw Exception('Erro inesperado ao registrar compra.');
    }
  }
}
