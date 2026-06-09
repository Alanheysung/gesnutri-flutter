import 'package:dio/dio.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/usuarios_model.dart';

class UsuarioService {
  final ApiClient apiClient;

  UsuarioService(this.apiClient);

  // Listar todos os usuários
  Future<List<UsuarioModel>> listar() async {
    try {
      final response = await apiClient.dio.get('/usuarios');
      final data = response.data;

      if (data is Map<String, dynamic> && data['usuarios'] is List) {
        return (data['usuarios'] as List)
            .map((item) => UsuarioModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao listar usuários.'
          : 'Erro ao listar usuários.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL LISTAR USUARIOS: $e');
      throw Exception('Erro inesperado ao listar usuários.');
    }
  }

  // Criar usuário
  Future<UsuarioModel> criar(Map<String, dynamic> dados) async {
    try {
      final response = await apiClient.dio.post(
        '/usuarios',
        data: dados,
      );
      return UsuarioModel.fromJson(response.data['usuario']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao criar usuário.'
          : 'Erro ao criar usuário.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL CRIAR USUARIO: $e');
      throw Exception('Erro inesperado ao criar usuário.');
    }
  }

  // Editar usuário
  Future<UsuarioModel> editar(String id, Map<String, dynamic> dados) async {
    try {
      final response = await apiClient.dio.put(
        '/usuarios/$id',
        data: dados,
      );
      return UsuarioModel.fromJson(response.data['usuario']);

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao editar usuário.'
          : 'Erro ao editar usuário.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL EDITAR USUARIO: $e');
      throw Exception('Erro inesperado ao editar usuário.');
    }
  }

  // Deletar usuário
  Future<void> deletar(String id) async {
    try {
      await apiClient.dio.delete('/usuarios/$id');

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao deletar usuário.'
          : 'Erro ao deletar usuário.';
      throw Exception(mensagem);

    } catch (e) {
      print('ERRO REAL DELETAR USUARIO: $e');
      throw Exception('Erro inesperado ao deletar usuário.');
    }
  }
}