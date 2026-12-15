import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_kuliah_app/data/models/tugas.dart';

void main() {
  group('Aturan Bisnis isTerlambat', () {
    final deadline = DateTime(2026, 12, 10, 12, 0);

    test('mengembalikan true jika lewat tenggat dan status Belum Selesai', () {
      final tugas = Tugas(
        mataKuliahId: 1,
        judul: 'Laporan Praktikum',
        deadline: deadline,
        status: Tugas.statusBelumSelesai,
      );

      final waktuSesudahDeadline = DateTime(2026, 12, 10, 12, 1);
      expect(tugas.isTerlambat(waktuSesudahDeadline), isTrue);
    });

    test('mengembalikan false jika lewat tenggat tetapi status Selesai', () {
      final tugas = Tugas(
        mataKuliahId: 1,
        judul: 'Laporan Praktikum',
        deadline: deadline,
        status: Tugas.statusSelesai,
      );

      final waktuSesudahDeadline = DateTime(2026, 12, 12, 8, 0);
      expect(tugas.isTerlambat(waktuSesudahDeadline), isFalse);
    });

    test('mengembalikan false jika belum melewati tenggat', () {
      final tugas = Tugas(
        mataKuliahId: 1,
        judul: 'Laporan Praktikum',
        deadline: deadline,
        status: Tugas.statusBelumSelesai,
      );

      final waktuSebelumDeadline = DateTime(2026, 12, 10, 11, 59);
      expect(tugas.isTerlambat(waktuSebelumDeadline), isFalse);
    });
  });
}