import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/usuario.dart';
import '../models/receita.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('catalogo_receitas.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        senha TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE receitas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        ingredientes TEXT NOT NULL,
        modo_preparo TEXT NOT NULL,
        categoria TEXT NOT NULL,
        tempo_preparo INTEGER NOT NULL,
        usuario_id INTEGER NOT NULL,
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> insertUsuario(Usuario usuario) async {
    final db = await database;
    return await db.insert('usuarios', usuario.toMap());
  }

  Future<Usuario?> login(String email, String senha) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'email = ? AND senha = ?',
      whereArgs: [email, senha],
    );
    if (result.isNotEmpty) {
      return Usuario.fromMap(result.first);
    }
    return null;
  }

  Future<bool> emailExiste(String email) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  Future<int> insertReceita(Receita receita) async {
    final db = await database;
    return await db.insert('receitas', receita.toMap());
  }

  Future<int> updateReceita(Receita receita) async {
    final db = await database;
    return await db.update(
      'receitas',
      receita.toMap(),
      where: 'id = ?',
      whereArgs: [receita.id],
    );
  }

  Future<int> deleteReceita(int id) async {
    final db = await database;
    return await db.delete(
      'receitas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Receita>> getReceitasByUsuario(int usuarioId) async {
    final db = await database;
    final result = await db.query(
      'receitas',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'titulo ASC',
    );
    return result.map((map) => Receita.fromMap(map)).toList();
  }

  Future<Map<String, int>> getContagemPorCategoria(int usuarioId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT categoria, COUNT(*) as total
      FROM receitas
      WHERE usuario_id = ?
      GROUP BY categoria
      ORDER BY total DESC
    ''', [usuarioId]);

    final map = <String, int>{};
    for (final row in result) {
      map[row['categoria'] as String] = row['total'] as int;
    }
    return map;
  }
}
