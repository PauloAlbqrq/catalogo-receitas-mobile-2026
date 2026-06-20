import 'package:flutter/foundation.dart';
import '../models/receita.dart';
import '../database/database_helper.dart';

class ReceitaProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Receita> _todasReceitas = [];
  String? _categoriaSelecionada;
  int? _usuarioId;

  List<Receita> get receitasFiltradas {
    if (_categoriaSelecionada == null || _categoriaSelecionada == 'Todas') {
      return _todasReceitas;
    }
    return _todasReceitas
        .where((r) => r.categoria == _categoriaSelecionada)
        .toList();
  }

  String? get categoriaSelecionada => _categoriaSelecionada;
  int get totalReceitas => _todasReceitas.length;
  int get totalFiltrado => receitasFiltradas.length;

  Map<String, int> get contagemPorCategoria {
    final map = <String, int>{};
    for (final receita in _todasReceitas) {
      map[receita.categoria] = (map[receita.categoria] ?? 0) + 1;
    }
    return map;
  }

  List<String> get categorias {
    final cats = _todasReceitas.map((r) => r.categoria).toSet().toList();
    cats.sort();
    return cats;
  }

  Future<void> carregarReceitas(int usuarioId) async {
    _usuarioId = usuarioId;
    _todasReceitas = await _dbHelper.getReceitasByUsuario(usuarioId);
    notifyListeners();
  }

  Future<void> adicionarReceita(Receita receita) async {
    await _dbHelper.insertReceita(receita);
    if (_usuarioId != null) {
      _todasReceitas = await _dbHelper.getReceitasByUsuario(_usuarioId!);
    }
    notifyListeners();
  }

  Future<void> atualizarReceita(Receita receita) async {
    await _dbHelper.updateReceita(receita);
    if (_usuarioId != null) {
      _todasReceitas = await _dbHelper.getReceitasByUsuario(_usuarioId!);
    }
    notifyListeners();
  }

  Future<void> excluirReceita(int id) async {
    await _dbHelper.deleteReceita(id);
    if (_usuarioId != null) {
      _todasReceitas = await _dbHelper.getReceitasByUsuario(_usuarioId!);
    }
    notifyListeners();
  }

  void filtrarPorCategoria(String? categoria) {
    _categoriaSelecionada = (categoria == 'Todas') ? null : categoria;
    notifyListeners();
  }
}
