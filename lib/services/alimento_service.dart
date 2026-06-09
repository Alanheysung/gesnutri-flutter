import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/alimentos_model.dart';

class AlimentoService {
  final ApiClient apiClient;

  AlimentoService(this.apiClient);

  //Listar todos os alimentos
  Future<List<AlimentosModel>> listar() async {
    try {
      final response = await apiClient.dio.get('/alimentos');
      final data = response.data;

      if (data is Map<String, dynamic> && data['alimentos'] is List) {
        return (data['alimentos'] as List)
            .map(
                (item) => AlimentosModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar alimentos.'
          : 'Erro ao listar alimentos.';
      throw Exception(mensagem);
    } catch (e) {
      throw Exception('Erro inesperado ao listar alimentos.');
    }
  }

  //Buscar um alimento por ID
  Future<AlimentosModel> buscarPorId(String id) async {
    try {
      final response = await apiClient.dio.get('alimentos/$id');
      return AlimentosModel.fromJson(response.data);
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar alimentos'
          : 'Erro ao listar alimentos';
      throw Exception(mensagem);
    } catch (e) {
      throw Exception('Erro inesperado ao listar alimentos.');
    }
  }

  //Criar novo alimento
  Future<AlimentosModel> criar(AlimentosModel alimento) async {
    try {
      final response = await apiClient.dio.post(
        '/alimentos',
        data: alimento.toJson(),
      );
      return AlimentosModel.fromJson(response.data['alimento']);
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao criar alimento.'
          : 'Erro ao criar alimento.';
      throw Exception(mensagem);
    } catch (e) {
      throw Exception('Erro inesperado ao criar alimento.');
    }
  }

  // Editar alimento
  Future<AlimentosModel> editar(String id, AlimentosModel alimento) async {
    try {
      final response = await apiClient.dio.put(
        '/alimentos/$id',
        data: alimento.toJson(),
      );
      return AlimentosModel.fromJson(response.data['alimento']);
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao editar alimento.'
          : 'Erro ao editar alimento.';
      throw Exception(mensagem);
    } catch (e) {
      throw Exception('Erro inesperado ao editar alimento.');
    }
  }

  // Deletar alimento
  Future<void> deletar(String id) async {
    try {
      await apiClient.dio.delete('/alimentos/$id');
    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao deletar alimento.'
          : 'Erro ao deletar alimento.';
      throw Exception(mensagem);
    } catch (e) {
      throw Exception('Erro inesperado ao deletar alimento.');
    }
  }
}
