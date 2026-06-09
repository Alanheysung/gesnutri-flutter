import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/usuarios_model.dart';
import 'package:flutter_control_estoque/services/usuario_service.dart';

class UsuarioController extends ChangeNotifier {
  final UsuarioService service;

  UsuarioController(this.service);

  List<UsuarioModel> usuarios = [];
  bool isLoading = false;
  String? erro;

  // Listar usuários
  Future<void> carregarUsuarios() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      usuarios = await service.listar();
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Criar usuário
  Future<bool> criar({
    required String nome,
    required String email,
    required String senha,
    required String tipo,
    required String escolaId,
  }) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final novo = await service.criar({
        'nome':  nome,
        'email': email,
        'senha': senha,
        'tipo':  tipo,
        'escola_id': escolaId,
      });
      usuarios.add(novo);
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Editar usuário
  Future<bool> editar(String id, {
    required String nome,
    required String email,
    required String tipo,
  }) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final atualizado = await service.editar(id, {
        'nome':  nome,
        'email': email,
        'tipo':  tipo,
      });
      final index = usuarios.indexWhere((u) => u.id == id);
      if (index != -1) usuarios[index] = atualizado;
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Deletar usuário
  Future<bool> deletar(String id) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      await service.deletar(id);
      usuarios.removeWhere((u) => u.id == id);
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Label do tipo do usuário
  String labelTipo(String tipo) {
    const tipos = {
      'admin':          'Administrador',
      'gestor':         'Gestor',
      'nutricionista':  'Nutricionista',
      'diretor':        'Diretor',
      'merendeira':     'Merendeira',
    };
    return tipos[tipo] ?? tipo;
  }
}