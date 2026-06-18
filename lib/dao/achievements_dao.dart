import 'package:sqflite/sqflite.dart';

import '../database/database_provider.dart';
import '../models/achievements.dart';

class AchievementDao {
  final _dbProvider = DatabaseProvider.instance;

  Future<bool> salvar(Achievement achievement) async {
    final db     = await _dbProvider.database;
    final valores = achievement.toMap();

    final registrosAtualizados = await db.update(
      Achievement.NOME_TABELA,
      valores,
      where: '${Achievement.CAMPO_ID} = ?',
      whereArgs: [achievement.id],
    );

    if (registrosAtualizados == 0) {
      final rowId = await db.insert(Achievement.NOME_TABELA, valores);
      return rowId > 0;
    }

    return registrosAtualizados > 0;
  }

  Future<void> salvarTodos(List<Achievement> achievements) async {
    final db = await _dbProvider.database;
    final batch = db.batch();

    for (final a in achievements) {
      batch.insert(
        Achievement.NOME_TABELA,
        a.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> listarTodos() async {
    final db = await _dbProvider.database;
    return db.query(
      Achievement.NOME_TABELA,
      columns: [
        Achievement.CAMPO_ID,
        Achievement.CAMPO_IS_UNLOCKED,
        Achievement.CAMPO_PROGRESS,
        Achievement.CAMPO_UNLOCKED_AT,
      ],
    );
  }

  Future<Map<String, dynamic>?> buscarPorId(String id) async {
    final db      = await _dbProvider.database;
    final result  = await db.query(
      Achievement.NOME_TABELA,
      where: '${Achievement.CAMPO_ID} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<bool> atualizarProgresso(String id, int novoProgresso,
      {bool desbloquear = false, DateTime? unlockedAt}) async {
    final db = await _dbProvider.database;

    final valores = <String, dynamic>{
      Achievement.CAMPO_PROGRESS: novoProgresso,
    };

    if (desbloquear) {
      valores[Achievement.CAMPO_IS_UNLOCKED] = 1;
      valores[Achievement.CAMPO_UNLOCKED_AT] =
          (unlockedAt ?? DateTime.now()).toIso8601String();
    }

    final rows = await db.update(
      Achievement.NOME_TABELA,
      valores,
      where: '${Achievement.CAMPO_ID} = ?',
      whereArgs: [id],
    );
    return rows > 0;
  }

  Future<int> contarDesbloqueadas() async {
    final db     = await _dbProvider.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as c FROM ${Achievement.NOME_TABELA} '
          'WHERE ${Achievement.CAMPO_IS_UNLOCKED} = 1',
    );
    return result.first['c'] as int;
  }
}