import '../database_helper.dart';
import '../models/tugas.dart';

class TugasRepository {
  final DatabaseHelper _dbHelper;

  TugasRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> insert(Tugas item) async {
    final db = await _dbHelper.database;
    return db.insert('tugas', item.toMap());
  }

  Future<List<Tugas>> getAll({
    int? mataKuliahId,
    String? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;

    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (mataKuliahId != null) {
      whereClauses.add('t.mata_kuliah_id = ?');
      whereArgs.add(mataKuliahId);
    }

    if (status != null && status.isNotEmpty && status != 'Semua') {
      whereClauses.add('t.status = ?');
      whereArgs.add(status);
    }

    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('LOWER(t.judul) LIKE ?');
      whereArgs.add('%${query.trim().toLowerCase()}%');
    }

    final whereSql =
        whereClauses.isEmpty ? '' : 'WHERE ${whereClauses.join(' AND ')}';

    final rows = await db.rawQuery('''
      SELECT
        t.id,
        t.mata_kuliah_id,
        mk.nama AS nama_mata_kuliah,
        t.judul,
        t.deskripsi,
        t.deadline,
        t.status
      FROM tugas t
      INNER JOIN mata_kuliah mk ON mk.id = t.mata_kuliah_id
      $whereSql
      ORDER BY t.deadline ASC
    ''', whereArgs);

    return rows.map((row) => Tugas.fromMap(row)).toList();
  }

  Future<int> update(Tugas item) async {
    if (item.id == null) {
      throw ArgumentError('ID tugas tidak boleh null saat update');
    }
    final db = await _dbHelper.database;
    return db.update(
      'tugas',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}