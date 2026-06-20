import '../models/usuario.dart';
import '../models/receita.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._init();
  bool _inicializado = false;

  final Map<String, List<Map<String, dynamic>>> _tabelas = {};
  final Map<String, int> _contadores = {};

  DatabaseHelper._init();

  factory DatabaseHelper() => _instance;

  void _garantirInicializado() {
    if (_inicializado) return;
    _tabelas['usuarios'] = [];
    _tabelas['receitas'] = [];
    _contadores['usuarios'] = 0;
    _contadores['receitas'] = 0;
    _inicializado = true;
  }

  int _proximoId(String tabela) {
    _contadores[tabela] = (_contadores[tabela] ?? 0) + 1;
    return _contadores[tabela]!;
  }

  List<Map<String, dynamic>> _aplicarWhere(
    List<Map<String, dynamic>> linhas,
    String where,
    List<dynamic> whereArgs,
  ) {
    if (where.isEmpty) return linhas;
    final condicoes = where.split(' AND ');
    return linhas.where((linha) {
      var argIndex = 0;
      return condicoes.every((cond) {
        final partes = cond.trim().split(' = ');
        if (partes.length != 2 || partes[1] != '?') return true;
        final coluna = partes[0];
        final valorEsperado = whereArgs[argIndex++];
        return linha[coluna] == valorEsperado;
      });
    }).toList();
  }

  List<Map<String, dynamic>> _ordenar(
    List<Map<String, dynamic>> linhas,
    String? orderBy,
  ) {
    if (orderBy == null) return linhas;
    final ordenado = List<Map<String, dynamic>>.from(linhas);
    final coluna = orderBy.replaceAll(' ASC', '').replaceAll(' DESC', '').trim();
    final desc = orderBy.contains(' DESC');
    ordenado.sort((a, b) {
      final va = a[coluna] as Comparable;
      final vb = b[coluna] as Comparable;
      return desc ? vb.compareTo(va) : va.compareTo(vb);
    });
    return ordenado;
  }

  Future<int> insertUsuario(Usuario usuario) async {
    _garantirInicializado();
    final mapa = Map<String, dynamic>.from(usuario.toMap());
    if (mapa['id'] == null) {
      mapa['id'] = _proximoId('usuarios');
    }
    _tabelas['usuarios']!.add(mapa);
    return mapa['id'] as int;
  }

  Future<Usuario?> login(String email, String senha) async {
    _garantirInicializado();
    final resultado = _aplicarWhere(
      _tabelas['usuarios']!,
      'email = ? AND senha = ?',
      [email, senha],
    );
    if (resultado.isNotEmpty) {
      return Usuario.fromMap(resultado.first);
    }
    return null;
  }

  Future<bool> emailExiste(String email) async {
    _garantirInicializado();
    final resultado = _aplicarWhere(
      _tabelas['usuarios']!,
      'email = ?',
      [email],
    );
    return resultado.isNotEmpty;
  }

  Future<int> insertReceita(Receita receita) async {
    _garantirInicializado();
    final mapa = Map<String, dynamic>.from(receita.toMap());
    if (mapa['id'] == null) {
      mapa['id'] = _proximoId('receitas');
    }
    _tabelas['receitas']!.add(mapa);
    return mapa['id'] as int;
  }

  Future<int> updateReceita(Receita receita) async {
    _garantirInicializado();
    int count = 0;
    final alvos = _aplicarWhere(
      _tabelas['receitas']!,
      'id = ?',
      [receita.id],
    );
    for (final linha in alvos) {
      final novoMapa = receita.toMap();
      novoMapa['id'] = receita.id;
      linha.addAll(novoMapa);
      count++;
    }
    return count;
  }

  Future<int> deleteReceita(int id) async {
    _garantirInicializado();
    final antes = _tabelas['receitas']!.length;
    _tabelas['receitas']!.removeWhere((linha) => linha['id'] == id);
    return antes - _tabelas['receitas']!.length;
  }

  Future<List<Receita>> getReceitasByUsuario(int usuarioId) async {
    _garantirInicializado();
    var resultado = _aplicarWhere(
      _tabelas['receitas']!,
      'usuario_id = ?',
      [usuarioId],
    );
    resultado = _ordenar(resultado, 'titulo ASC');
    return resultado.map((mapa) => Receita.fromMap(mapa)).toList();
  }

  Future<Map<String, int>> getContagemPorCategoria(int usuarioId) async {
    _garantirInicializado();
    final receitas = _aplicarWhere(
      _tabelas['receitas']!,
      'usuario_id = ?',
      [usuarioId],
    );
    final mapa = <String, int>{};
    for (final receita in receitas) {
      final cat = receita['categoria'] as String;
      mapa[cat] = (mapa[cat] ?? 0) + 1;
    }
    final ordenado = Map<String, int>.fromEntries(
      mapa.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return ordenado;
  }
}
