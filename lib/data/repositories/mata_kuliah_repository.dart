import '../database_helper.dart';
import '../models/mata_kuliah.dart';

class MataKuliahRepository {
  final DatabaseHelper _dbHelper;

  MataKuliahRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> insert(MataKuliah item) async {
    final db = await _dbHelper.database;
    return db.insert('mata_kuliah', item.toMap());
  }

  Future<List<MataKuliah>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('mata_kuliah', orderBy: 'nama ASC');
    return rows.map((row) => MataKuliah.fromMap(row)).toList();
  }

  Future<int> update(MataKuliah item) async {
    if (item.id == null) {
      throw ArgumentError('ID mata kuliah tidak boleh null saat update');
    }
    final db = await _dbHelper.database;
    return db.update(
      'mata_kuliah',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('mata_kuliah', where: 'id = ?', whereArgs: [id]);
  }
}