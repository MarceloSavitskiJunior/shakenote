import '../database/database_provider.dart';
import '../models/todo.dart';

class TodoDao {
  final _dbProvider = DatabaseProvider.instance;

  Future<bool> salvar(Todo todo) async {
    final db     = await _dbProvider.database;
    final valores = todo.toMap();

    final registrosAtualizados = await db.update(
      Todo.NOME_TABELA,
      valores,
      where: '${Todo.CAMPO_ID} = ?',
      whereArgs: [todo.id],
    );

    if (registrosAtualizados == 0) {
      final rowId = await db.insert(Todo.NOME_TABELA, valores);
      return rowId > 0;
    }

    return registrosAtualizados > 0;
  }

  Future<bool> excluir(String id) async {
    final db = await _dbProvider.database;
    final registrosRemovidos = await db.delete(
      Todo.NOME_TABELA,
      where: '${Todo.CAMPO_ID} = ?',
      whereArgs: [id],
    );
    return registrosRemovidos > 0;
  }

  Future<void> excluirTodos() async {
    final db = await _dbProvider.database;
    await db.delete(Todo.NOME_TABELA);
  }

  Future<void> excluirConcluidas() async {
    final db = await _dbProvider.database;
    await db.delete(
      Todo.NOME_TABELA,
      where: '${Todo.CAMPO_IS_COMPLETED} = 1 AND ${Todo.CAMPO_IS_DAILY} = 0',
    );
  }

  Future<List<Todo>> listar({
    String filtro            = '',
    String filtroCategoria   = '',
    String campoOrdenacao    = Todo.CAMPO_CREATED_AT,
    bool usarOrdemDecrescente = true,
    bool? apenasAtivas,
    bool? apenasDiarias,
  }) async {
    final db = await _dbProvider.database;

    final condicoes = <String>[];
    final args = <dynamic>[];

    if (filtro.isNotEmpty) {
      condicoes.add(
          "UPPER(${Todo.CAMPO_TITLE}) LIKE UPPER(?)");
      args.add('%$filtro%');
    }

    if (filtroCategoria.isNotEmpty) {
      condicoes.add('${Todo.CAMPO_CATEGORY} = ?');
      args.add(filtroCategoria);
    }

    if (apenasAtivas == true) {
      condicoes.add('${Todo.CAMPO_IS_COMPLETED} = 0');
    } else if (apenasAtivas == false) {
      condicoes.add('${Todo.CAMPO_IS_COMPLETED} = 1');
    }

    if (apenasDiarias == true) {
      condicoes.add('${Todo.CAMPO_IS_DAILY} = 1');
    }

    final String? where =
    condicoes.isNotEmpty ? condicoes.join(' AND ') : null;

    final orderBy =
        '$campoOrdenacao ${usarOrdemDecrescente ? 'DESC' : 'ASC'}';

    final resultado = await db.query(
      Todo.NOME_TABELA,
      columns: [
        Todo.CAMPO_ID,
        Todo.CAMPO_TITLE,
        Todo.CAMPO_DESCRIPTION,
        Todo.CAMPO_IS_COMPLETED,
        Todo.CAMPO_PRIORITY,
        Todo.CAMPO_CREATED_AT,
        Todo.CAMPO_CATEGORY,
        Todo.CAMPO_IS_DAILY,
        Todo.CAMPO_COMPLETED_AT,
      ],
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return resultado.map((m) => Todo.fromMap(m)).toList();
  }

  Future<Todo?> buscarPorId(String id) async {
    final db = await _dbProvider.database;
    final resultado = await db.query(
      Todo.NOME_TABELA,
      where: '${Todo.CAMPO_ID} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (resultado.isEmpty) return null;
    return Todo.fromMap(resultado.first);
  }

  Future<void> resetarDiariasVencidas() async {
    final db  = await _dbProvider.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();

    await db.update(
      Todo.NOME_TABELA,
      {
        Todo.CAMPO_IS_COMPLETED: 0,
        Todo.CAMPO_COMPLETED_AT: null,
      },
      where: '''
        ${Todo.CAMPO_IS_DAILY}     = 1
        AND ${Todo.CAMPO_IS_COMPLETED} = 1
        AND ${Todo.CAMPO_COMPLETED_AT} < ?
      ''',
      whereArgs: [today],
    );
  }

  Future<int> contarTotal() async {
    final db = await _dbProvider.database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as c FROM ${Todo.NOME_TABELA}');
    return result.first['c'] as int;
  }

  Future<int> contarConcluidas() async {
    final db = await _dbProvider.database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as c FROM ${Todo.NOME_TABELA} WHERE ${Todo.CAMPO_IS_COMPLETED} = 1');
    return result.first['c'] as int;
  }
}