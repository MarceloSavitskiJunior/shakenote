import 'package:sqflite/sqflite.dart';
import '../models/todo.dart';

class DatabaseProvider {
  static const _dbName    = 'shakenote.db';
  static const _dbVersion = 1;

  // Construtor privado nomeado — mesmo padrão do exemplo
  DatabaseProvider._internal();
  static final DatabaseProvider instance = DatabaseProvider._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final dbPath = '$databasePath/$_dbName';

    return openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ── Criação do schema ──────────────────────────────────────────────────────

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${Todo.NOME_TABELA} (
        ${Todo.CAMPO_ID}           TEXT    PRIMARY KEY,
        ${Todo.CAMPO_TITLE}        TEXT    NOT NULL,
        ${Todo.CAMPO_DESCRIPTION}  TEXT,
        ${Todo.CAMPO_IS_COMPLETED} INTEGER NOT NULL DEFAULT 0,
        ${Todo.CAMPO_PRIORITY}     INTEGER NOT NULL DEFAULT 1,
        ${Todo.CAMPO_CREATED_AT}   TEXT    NOT NULL,
        ${Todo.CAMPO_CATEGORY}     TEXT,
        ${Todo.CAMPO_IS_DAILY}     INTEGER NOT NULL DEFAULT 0,
        ${Todo.CAMPO_COMPLETED_AT} TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {

  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}