import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/receita.dart';
import '../providers/receita_provider.dart';

class ReceitaFormScreen extends StatefulWidget {
  final int usuarioId;
  final Receita? receita;

  const ReceitaFormScreen({super.key, required this.usuarioId, this.receita});

  @override
  State<ReceitaFormScreen> createState() => _ReceitaFormScreenState();
}

class _ReceitaFormScreenState extends State<ReceitaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _ingredientesController;
  late final TextEditingController _modoPreparoController;
  late final TextEditingController _tempoPreparoController;

  String _categoriaSelecionada = 'Almoço';
  bool get _isEditando => widget.receita != null;

  static const _categorias = [
    'Café da manhã',
    'Almoço',
    'Jantar',
    'Sobremesa',
    'Lanche',
    'Bebida',
    'Entrada',
    'Salada',
  ];

  @override
  void initState() {
    super.initState();
    final r = widget.receita;
    _tituloController = TextEditingController(text: r?.titulo ?? '');
    _ingredientesController = TextEditingController(text: r?.ingredientes ?? '');
    _modoPreparoController = TextEditingController(text: r?.modoPreparo ?? '');
    _tempoPreparoController = TextEditingController(
      text: r != null ? r.tempoPreparo.toString() : '',
    );
    if (r != null) {
      _categoriaSelecionada = r.categoria;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _ingredientesController.dispose();
    _modoPreparoController.dispose();
    _tempoPreparoController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final receita = Receita(
      id: widget.receita?.id,
      titulo: _tituloController.text.trim(),
      ingredientes: _ingredientesController.text.trim(),
      modoPreparo: _modoPreparoController.text.trim(),
      categoria: _categoriaSelecionada,
      tempoPreparo: int.parse(_tempoPreparoController.text.trim()),
      usuarioId: widget.usuarioId,
    );

    final provider = context.read<ReceitaProvider>();
    if (_isEditando) {
      await provider.atualizarReceita(receita);
    } else {
      await provider.adicionarReceita(receita);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditando ? 'Editar Receita' : 'Nova Receita'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o título' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _categoriaSelecionada,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                ),
                items: _categorias
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _categoriaSelecionada = v);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ingredientesController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Ingredientes',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe os ingredientes' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _modoPreparoController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Modo de Preparo',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o modo de preparo' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tempoPreparoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tempo de Preparo (minutos)',
                  border: OutlineInputBorder(),
                  suffixText: 'min',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Informe o tempo';
                  final n = int.tryParse(v.trim());
                  if (n == null || n <= 0) return 'Valor inválido';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _salvar,
                icon: Icon(_isEditando ? Icons.save : Icons.add),
                label: Text(_isEditando ? 'Salvar Alterações' : 'Adicionar Receita'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
