import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/models/auth_model.dart';

class AuthService {
  final ApiClient apiClient;

  AuthService(this.apiClient);

  // Login
  Future<AuthModel> login(String email, String senha) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'senha': senha},
      );

      final auth = AuthModel.fromJson(response.data);

      // Salva o token localmente
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token',    auth.token);
      await prefs.setString('id',       auth.id);
      await prefs.setString('nome',     auth.nome);
      await prefs.setString('email',    auth.email);
      await prefs.setString('tipo',     auth.tipo);
      await prefs.setString('escolaId', auth.escolaId);

      return auth;

    } on DioException catch (e) {
      final data = e.response?.data;
      final mensagem = (data is Map<String, dynamic>)
          ? data['mensagem'] ?? 'Erro ao fazer login.'
          : 'Erro ao fazer login.';
      throw Exception(mensagem);

    } catch (e) {
      throw Exception('Erro inesperado ao fazer login.');
    }
  }

  // Verificar se já está logado
  Future<AuthModel?> verificarSessao() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) return null;

      return AuthModel(
        token:    token,
        id:       prefs.getString('id')       ?? '',
        nome:     prefs.getString('nome')     ?? '',
        email:    prefs.getString('email')    ?? '',
        tipo:     prefs.getString('tipo')     ?? '',
        escolaId: prefs.getString('escolaId') ?? '',
      );
    } catch (e) {
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<bool> verificarSistemaConfigurado() async {
  try {
    final response = await apiClient.dio.get('/escolas');
    final data = response.data;
    if (data is Map<String, dynamic> && data['escolas'] is List) {
      return (data['escolas'] as List).isNotEmpty;
    }
    return false;
  } catch (e) {
    return false;
  }
}
}