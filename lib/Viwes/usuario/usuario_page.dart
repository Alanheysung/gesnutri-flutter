import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/config/app_config.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/usuario_controller.dart';
import 'package:flutter_control_estoque/models/usuarios_model.dart';

class UsuarioPage extends StatefulWidget {
  const UsuarioPage({super.key});

  @override
  State<UsuarioPage> createState() => _UsuarioPageState();
}

class _UsuarioPageState extends State<UsuarioPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<UsuarioController>().carregarUsuarios();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UsuarioController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Usuários')),
      body: _buildBody(controller),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(UsuarioController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(child: Text(controller.erro!));
    }

    if (controller.usuarios.isEmpty) {
      return const Center(child: Text('Nenhum usuário cadastrado.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.usuarios.length,
      itemBuilder: (context, index) {
        final usuario = controller.usuarios[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: Text(
                usuario.nome.isNotEmpty
                    ? usuario.nome[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              usuario.nome,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(usuario.email),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _corTipo(usuario.tipo).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    controller.labelTipo(usuario.tipo),
                    style: TextStyle(
                      fontSize: 12,
                      color: _corTipo(usuario.tipo),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () =>
                      _abrirFormulario(context, usuario: usuario),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmarDelecao(context, usuario),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Cor por tipo de usuário
  Color _corTipo(String tipo) {
    const cores = {
      'admin':         Colors.purple,
      'gestor':        Colors.blue,
      'nutricionista': Colors.green,
      'diretor':       Colors.orange,
      'merendeira':    Colors.teal,
    };
    return cores[tipo] ?? Colors.grey;
  }

  // Formulário de criar/editar
  void _abrirFormulario(BuildContext context, {UsuarioModel? usuario}) {
    final nomeController = TextEditingController(text: usuario?.nome ?? '');
    final emailController = TextEditingController(text: usuario?.email ?? '');
    final senhaController = TextEditingController();
    final controller = context.read<UsuarioController>();
    final isEdicao = usuario != null;
    String tipoSelecionado = usuario?.tipo ?? 'merendeira';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdicao ? 'Editar Usuário' : 'Novo Usuário',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: nomeController,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),

              // Senha só aparece no cadastro
              if (!isEdicao) ...[
                TextField(
                  controller: senhaController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Senha'),
                ),
                const SizedBox(height: 12),
              ],

              // Dropdown de tipo
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Tipo'),
                value: tipoSelecionado,
                items: const [
                  DropdownMenuItem(
                    value: 'admin',
                    child: Text('Administrador'),
                  ),
                  DropdownMenuItem(
                    value: 'gestor',
                    child: Text('Gestor'),
                  ),
                  DropdownMenuItem(
                    value: 'nutricionista',
                    child: Text('Nutricionista'),
                  ),
                  DropdownMenuItem(
                    value: 'diretor',
                    child: Text('Diretor'),
                  ),
                  DropdownMenuItem(
                    value: 'merendeira',
                    child: Text('Merendeira'),
                  ),
                ],
                onChanged: (v) =>
                    setModalState(() => tipoSelecionado = v ?? tipoSelecionado),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () async {
                  bool sucesso;

                  if (isEdicao) {
                    sucesso = await controller.editar(
                      usuario.id,
                      nome:  nomeController.text,
                      email: emailController.text,
                      tipo:  tipoSelecionado,
                    );
                  } else {
                    sucesso = await controller.criar(
                      nome:  nomeController.text,
                      email: emailController.text,
                      senha: senhaController.text,
                      tipo:  tipoSelecionado,
                      escolaId: AppConfig.escolaId,
                    );
                  }

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(sucesso
                            ? isEdicao
                                ? 'Usuário atualizado!'
                                : 'Usuário cadastrado!'
                            : controller.erro ?? 'Erro ao salvar.'),
                        backgroundColor: sucesso ? Colors.green : Colors.red,
                      ),
                    );
                  }
                },
                child: Text(isEdicao ? 'Salvar alterações' : 'Cadastrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Confirmação de exclusão
  void _confirmarDelecao(BuildContext context, UsuarioModel usuario) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja excluir "${usuario.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final controller = context.read<UsuarioController>();
              final sucesso = await controller.deletar(usuario.id);
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(sucesso
                        ? 'Usuário excluído!'
                        : controller.erro ?? 'Erro ao excluir.'),
                    backgroundColor: sucesso ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}