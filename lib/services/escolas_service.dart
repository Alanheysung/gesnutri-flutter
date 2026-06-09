import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/escolas_model.dart';

class EscolaService {
  final ApiClient apiClient;

  EscolaService(this.apiClient);

  // Listar todas as escolas
  Future<List<EscolaModel>> listar() async {
    try {
      final response = await apiClient.dio.get('/escolas');
      final data = response.data;

      if (data is Map<String, dynamic> && data['escolas'] is List) {
        return (data['escolas'] as List)
            .map((item) => EscolaModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar escolas.'
          : 'Erro ao listar escolas.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL LISTAR ESCOLAS: $e');
      throw Exception('Erro inesperado ao listar escolas.');
    }
  }

  // Criar nova escola
  Future<EscolaModel> criar(EscolaModel escola) async {
    try {
      final response = await apiClient.dio.post(
        '/escolas',
        data: escola.toJson(),
      );
      return EscolaModel.fromJson(response.data['escola']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao criar escola.'
          : 'Erro ao criar escola.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL CRIAR ESCOLA: $e');
      throw Exception('Erro inesperado ao criar escola.');
    }
  }

  // Editar escola
  Future<EscolaModel> editar(String id, EscolaModel escola) async {
    try {
      final response = await apiClient.dio.put(
        '/escolas/$id',
        data: escola.toJson(),
      );
      return EscolaModel.fromJson(response.data['escola']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao editar escola.'
          : 'Erro ao editar escola.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL EDITAR ESCOLA: $e');
      throw Exception('Erro inesperado ao editar escola.');
    }
  }

  // Deletar escola
  Future<void> deletar(String id) async {
    try {
      await apiClient.dio.delete('/escolas/$id');

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao deletar escola.'
          : 'Erro ao deletar escola.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL DELETAR ESCOLA: $e');
      throw Exception('Erro inesperado ao deletar escola.');
    }
  }
}