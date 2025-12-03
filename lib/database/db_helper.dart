import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/registro_model.dart';

class DBHelper {
  static const String _databaseName = 'disquera.db';
  static const int _databaseVersion = 1;
  static const String _tableName = 'registros';

  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        artista TEXT NOT NULL,
        genero TEXT NOT NULL
      )
    ''');
  }

  /// Insertar nuevo registro
  static Future<int> insert(Registro registro) async {
    final db = await database;
    return await db.insert(_tableName, registro.toMap());
  }

  /// Obtener todos los registros
  static Future<List<Registro>> getRegistros() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return List.generate(maps.length, (i) => Registro.fromMap(maps[i]));
  }

  /// Alias usado por el ViewModel
  static Future<List<Registro>> getAll() => getRegistros();

  /// Actualizar registro
  static Future<int> updateRegistro(Registro registro) async {
    final db = await database;
    return await db.update(
      _tableName,
      registro.toMap(),
      where: 'id = ?',
      whereArgs: [registro.id],
    );
  }

  /// Eliminar registro
  static Future<int> deleteRegistro(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

