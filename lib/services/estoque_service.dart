import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../core/network/api_client.dart';
import '../models/estoque_model.dart';

class EstoqueService {
  final ApiClient apiClient;

  EstoqueService(this.apiClient);

  Future<List<EstoqueModel>> listarPorEscola() async {
    try {
      final response = await apiClient.dio.get(
        '/estoque/escola/${AppConfig.escolaId}',
      );

      final data = response.data;

      if (data is Map<String, dynamic> && data['estoque'] is List) {
        return (data['estoque'] as List)
            .map((item) => EstoqueModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      if (data is List) {
        return data
            .map((item) => EstoqueModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data is Map<String, dynamic>
            ? e.response?.data['mensagem']?.toString() ??
                'Erro ao listar estoque.'
            : 'Erro ao listar estoque.',
      );
    } catch (e) {
      throw Exception('Erro inesperado ao listar estoque.');
    }
  }
}
