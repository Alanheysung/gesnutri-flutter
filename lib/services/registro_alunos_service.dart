import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/registro_alunos_model.dart';

class RegistroAlunosService {
  final ApiClient apiClient;

  RegistroAlunosService(this.apiClient);

  // Listar registros de uma escola
  Future<List<RegistroAlunosModel>> listarPorEscola(String escolaId) async {
    try {
      final response = await apiClient.dio.get(
        '/alunos/escola/$escolaId',
      );
      final data = response.data;

      if (data is Map<String, dynamic> && data['registros'] is List) {
        return (data['registros'] as List)
            .map((item) => RegistroAlunosModel.fromJson(
                item as Map<String, dynamic>))
            .toList();
      }

      return [];

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar registros.'
          : 'Erro ao listar registros.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL LISTAR REGISTROS: $e');
      throw Exception('Erro inesperado ao listar registros.');
    }
  }

  // Criar ou atualizar registro do mês
  Future<RegistroAlunosModel> salvar(RegistroAlunosModel registro) async {
    try {
      final response = await apiClient.dio.post(
        '/alunos',
        data: registro.toJson(),
      );
      return RegistroAlunosModel.fromJson(response.data['registro']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao salvar registro.'
          : 'Erro ao salvar registro.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL SALVAR REGISTRO: $e');
      throw Exception('Erro inesperado ao salvar registro.');
    }
  }
}