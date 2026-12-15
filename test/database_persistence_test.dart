import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tugas_kuliah_app/data/models/mata_kuliah.dart';
import 'package:tugas_kuliah_app/data/models/tugas.dart';

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final path = join(inMemoryDatabasePath, 'test_tugas_kuliah.db');
    db = await openDatabase(
      path,
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE mata_kuliah (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            kode TEXT NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE tugas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            mata_kuliah_id INTEGER NOT NULL,
            judul TEXT NOT NULL,
            deskripsi TEXT,
            deadline TEXT NOT NULL,
            status TEXT NOT NULL,
            FOREIGN KEY (mata_kuliah_id) REFERENCES mata_kuliah(id) ON DELETE RESTRICT
          )
        ''');
      },
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('menyimpan dan membaca kembali data mata kuliah serta tugas', () async {
    final mkId = await db.insert(
      'mata_kuliah',
      const MataKuliah(
        nama: 'Pemrograman Perangkat Bergerak',
        kode: 'TRPL-204',
      ).toMap(),
    );

    final tugasId = await db.insert(
      'tugas',
      Tugas(
        mataKuliahId: mkId,
        judul: 'Proyek Aplikasi Offline',
        deskripsi: 'Bangun dengan MVVM dan SQLite',
        deadline: DateTime(2026, 12, 20, 23, 59),
        status: Tugas.statusBelumSelesai,
      ).toMap(),
    );

    final rows = await db.rawQuery('''
      SELECT t.*, mk.nama AS nama_mata_kuliah
      FROM tugas t
      INNER JOIN mata_kuliah mk ON mk.id = t.mata_kuliah_id
      WHERE t.id = ?
    ''', [tugasId]);

    expect(rows.length, 1);
    final hasil = Tugas.fromMap(rows.first);
    expect(hasil.judul, 'Proyek Aplikasi Offline');
    expect(hasil.namaMataKuliah, 'Pemrograman Perangkat Bergerak');
  });

  test('menolak penghapusan mata kuliah yang masih memiliki tugas (ON DELETE RESTRICT)', () async {
    final mkId = await db.insert(
      'mata_kuliah',
      const MataKuliah(nama: 'Basis Data', kode: 'TRPL-201').toMap(),
    );

    await db.insert(
      'tugas',
      Tugas(
        mataKuliahId: mkId,
        judul: 'Normalisasi Tabel',
        deadline: DateTime(2026, 12, 18, 17, 0),
        status: Tugas.statusBelumSelesai,
      ).toMap(),
    );

    expect(
      () => db.delete('mata_kuliah', where: 'id = ?', whereArgs: [mkId]),
      throwsA(isA<DatabaseException>()),
    );
  });
}