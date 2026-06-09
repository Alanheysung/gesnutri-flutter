import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/config/app_config.dart';
import 'package:flutter_control_estoque/models/auth_model.dart';
import 'package:flutter_control_estoque/services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService service;

  AuthController(this.service);

  AuthModel? usuario;
  bool isLoading = false;
  bool isVerificando = true;
  bool isSistemaConfigurado = true; // ← adicionado
  String? erro;

  // Getters úteis
  bool get isLogado => usuario != null;
  String get escolaId => usuario?.escolaId ?? '';
  String get usuarioId => usuario?.id ?? '';
  String get nomeUsuario => usuario?.nome ?? '';
  String get token => usuario?.token ?? '';

  // ✅ verificarSessao atualizado
  Future<void> verificarSessao() async {
  isVerificando = true;
  notifyListeners();

  try {
    usuario = await service.verificarSessao();

    if (usuario != null) {
      // ← restaura os valores do AppConfig da sessão salva
      AppConfig.escolaId  = usuario!.escolaId;
      AppConfig.usuarioId = usuario!.id;
    } else {
      isSistemaConfigurado = await service.verificarSistemaConfigurado();
    }

  } catch (e) {
    usuario = null;
    isSistemaConfigurado = false;
  } finally {
    isVerificando = false;
    notifyListeners();
  }
}

  // Login
  Future<bool> login(String email, String senha) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      usuario = await service.login(email, senha);

       // ← atualiza o AppConfig com os dados do JWT
      AppConfig.escolaId  = usuario!.escolaId;
      AppConfig.usuarioId = usuario!.id;
      
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    await service.logout();
    usuario = null;
    notifyListeners();
  }
}