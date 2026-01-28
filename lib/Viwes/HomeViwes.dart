import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/Viwes/Usuario.dart';
import 'cardapio.dart';
import 'escola.dart';
import 'referencias_nutricionais.dart';
import 'preparacao.dart';
import 'Alimento.dart';
import 'Relatorio.dart';
import 'Refeicao.dart';

class HomeViews extends StatefulWidget {
  @override
  State<HomeViews> createState() => _HomeViewsState();
}

class _HomeViewsState extends State<HomeViews> {
  // Paleta bem próxima do layout da imagem (limpa + verde)
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;

  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final items = <_HomeItem>[
      _HomeItem(
        title: 'Escolas',
        description: 'Gerencie as instituições\ncadastradas no sistema',
        icon: Icons.home_work_rounded,
        screen: EscolaView(),
      ),
      _HomeItem(
        title: 'Cardápio',
        description: 'Crie e organize cardápios\nnutricionais',
        icon: Icons.restaurant_rounded,
        screen: CadastrarCardapio(),
      ),
      _HomeItem(
        title: 'Referências',
        description: 'Consulte valores nutricionais de\nreferência',
        icon: Icons.menu_book_rounded,
        screen: ReferenciasNutricionaisTela(),
      ),
      _HomeItem(
        title: 'Preparações',
        description: 'Configure receitas e modos de\npreparo',
        icon: Icons.soup_kitchen_rounded,
        screen: PreparacaoView(),
      ),
      _HomeItem(
        title: 'Alimentos',
        description: 'Cadastre e gerencie a base de\nalimentos',
        icon: Icons.apple_rounded,
        screen: AlimentosScreen(),
      ),
      _HomeItem(
        title: 'Refeições',
        description: 'Organize tipos e horários de\nrefeições',
        icon: Icons.dining_rounded,
        screen: RefeicoesPage(),
      ),
      _HomeItem(
        title: 'Relatórios',
        description: 'Visualize análises e estatísticas',
        icon: Icons.bar_chart_rounded,
        screen: Relatorio(),
      ),
      _HomeItem(
        title: 'Usuários',
        description: 'Administre contas e permissões',
        icon: Icons.person_rounded,
        screen: UsuarioScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        toolbarHeight: 70,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: _AppLogo(primary: primary, primarySoft: primarySoft),
        ),
        titleSpacing: 8,
        title: const Text(
          'GestNutri',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        actions: const [
          _SystemStatus(),
          SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Mantém o “miolo” centralizado como na imagem (tipo web)
            final double maxWidth = constraints.maxWidth >= 900 ? 980 : 99999;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 18),

                      // Título central
                      const Text(
                        'Gestão Nutricional',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Sistema completo para gerenciamento de alimentação\nescolar',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          color: textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Grid 4x2 (responsivo)
                      Expanded(
                        child: GridView.builder(
                          itemCount: items.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:
                                _crossAxisCount(constraints.maxWidth),
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio:
                                _childAspectRatio(constraints.maxWidth),
                          ),
                          itemBuilder: (context, index) {
                            final it = items[index];
                            return _HomeGridCard(
                              title: it.title,
                              description: it.description,
                              icon: it.icon,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => it.screen),
                              ),
                              primary: primary,
                              primarySoft: primarySoft,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Desenvolvido para uma alimentação escolar saudável e equilibrada',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Ajusta colunas conforme largura (mobile/tablet/desktop)
  int _crossAxisCount(double width) {
    if (width >= 1100) return 4; // desktop largo
    if (width >= 820) return 4; // desktop/landscape
    if (width >= 620) return 2; // tablet
    return 1; // celular
  }

  // Deixa o card “mais retangular” no desktop e mais alto no mobile
  double _childAspectRatio(double width) {
    if (width >= 820) return 1.55;
    if (width >= 620) return 1.65;
    return 1.90;
  }
}

class _HomeGridCard extends StatelessWidget {
  const _HomeGridCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    required this.primary,
    required this.primarySoft,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  final Color primary;
  final Color primarySoft;

  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
            boxShadow: [
              // sombra suave como na imagem
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
            color: surface,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // badge do ícone
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: primary, size: 26),
              ),
              const SizedBox(height: 14),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ✅ LOGO ALTERADA: agora carrega uma imagem genérica da web.
/// Depois é só trocar a URL por uma imagem sua.
class _AppLogo extends StatelessWidget {
  const _AppLogo({
    required this.primary,
    required this.primarySoft,
  });

  final Color primary;
  final Color primarySoft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        //color: primarySoft,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        'https://raw.githubusercontent.com/alancsiilva/-public-assets-logo-logo.png/main/logo.png', // 👈 imagem genérica (placeholder)
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // fallback caso não carregue (sem quebrar o layout)
          return Icon(
            Icons.eco_rounded,
            color: primary,
            size: 18,
          );
        },
      ),
    );
  }
}

class _SystemStatus extends StatelessWidget {
  const _SystemStatus();

  static const Color textSecondary = Color(0xFF6B7280);
  static const Color ok = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        children: const [
          SizedBox(width: 6),
          _StatusDot(color: ok),
          SizedBox(width: 8),
          Text(
            '',
            style: TextStyle(
              fontSize: 12.5,
              color: textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _HomeItem {
  final String title;
  final String description;
  final IconData icon;
  final Widget screen;

  _HomeItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.screen,
  });
}
