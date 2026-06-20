import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/receita_provider.dart';
import '../models/receita.dart';
import 'receita_form_screen.dart';
import 'receita_detalhes_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final int usuarioId;
  final String usuarioNome;

  const HomeScreen({super.key, required this.usuarioId, required this.usuarioNome});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReceitaProvider>().carregarReceitas(widget.usuarioId);
    });
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _confirmarExclusao(Receita receita) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir receita'),
        content: Text('Deseja excluir "${receita.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      context.read<ReceitaProvider>().excluirReceita(receita.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Receitas'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(widget.usuarioNome, style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: _logout,
          ),
        ],
      ),
      body: Consumer<ReceitaProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              _buildResumo(provider),
              _buildFiltroCategorias(provider),
              Expanded(
                child: provider.receitasFiltradas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.restaurant_menu,
                                size: 64, color: Theme.of(context).colorScheme.outline),
                            const SizedBox(height: 12),
                            Text(
                              provider.totalReceitas == 0
                                  ? 'Nenhuma receita cadastrada.'
                                  : 'Nenhuma receita nesta categoria.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: provider.receitasFiltradas.length,
                        itemBuilder: (context, index) {
                          final receita = provider.receitasFiltradas[index];
                          return Card(
                            child: ListTile(
                              title: Text(receita.titulo),
                              subtitle: Text(
                                '${receita.categoria}  ·  ${receita.tempoPreparo} min',
                              ),
                              leading: CircleAvatar(
                                child: Icon(
                                  _iconeCategoria(receita.categoria),
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'editar') {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ReceitaFormScreen(
                                          usuarioId: widget.usuarioId,
                                          receita: receita,
                                        ),
                                      ),
                                    );
                                  } else if (value == 'excluir') {
                                    _confirmarExclusao(receita);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'editar',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit),
                                        SizedBox(width: 8),
                                        Text('Editar'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'excluir',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Excluir', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReceitaDetalhesScreen(receita: receita),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReceitaFormScreen(usuarioId: widget.usuarioId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildResumo(ReceitaProvider provider) {
    final filtro = provider.categoriaSelecionada;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.restaurant_menu, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  filtro != null
                      ? 'Receitas em "$filtro": ${provider.totalFiltrado} de ${provider.totalReceitas}'
                      : 'Total de receitas: ${provider.totalReceitas}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFiltroCategorias(ReceitaProvider provider) {
    if (provider.categorias.isEmpty) return const SizedBox.shrink();

    final categoriasComTodas = ['Todas', ...provider.categorias];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: categoriasComTodas.map((cat) {
          final isSelected = cat == 'Todas'
              ? provider.categoriaSelecionada == null
              : cat == provider.categoriaSelecionada;
          final count = cat == 'Todas'
              ? provider.totalReceitas
              : provider.contagemPorCategoria[cat] ?? 0;
          return FilterChip(
            label: Text('$cat ($count)'),
            selected: isSelected,
            onSelected: (_) => provider.filtrarPorCategoria(cat),
            showCheckmark: false,
          );
        }).toList(),
      ),
    );
  }

  IconData _iconeCategoria(String categoria) {
    switch (categoria) {
      case 'Café da manhã':
        return Icons.free_breakfast;
      case 'Almoço':
      case 'Jantar':
        return Icons.dinner_dining;
      case 'Sobremesa':
        return Icons.icecream;
      case 'Lanche':
        return Icons.bakery_dining;
      case 'Bebida':
        return Icons.local_drink;
      case 'Salada':
        return Icons.eco;
      default:
        return Icons.restaurant;
    }
  }
}
