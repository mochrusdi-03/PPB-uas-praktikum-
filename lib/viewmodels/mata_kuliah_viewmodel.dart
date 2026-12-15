import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../data/models/mata_kuliah.dart';
import '../data/repositories/mata_kuliah_repository.dart';

enum ViewState { initial, loading, success, error }

class MataKuliahViewModel extends ChangeNotifier {
  final MataKuliahRepository _repository;

  MataKuliahViewModel({MataKuliahRepository? repository})
      : _repository = repository ?? MataKuliahRepository();

  ViewState _state = ViewState.initial;
  List<MataKuliah> _items = [];
  String? _errorMessage;

  ViewState get state => _state;
  List<MataKuliah> get items => List.unmodifiable(_items);
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _state == ViewState.success && _items.isEmpty;

  Future<void> loadMataKuliah() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.getAll();
      _state = ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar mata kuliah: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  Future<bool> tambahMataKuliah({
    required String nama,
    required String kode,
  }) async {
    final namaBersih = nama.trim();
    final kodeBersih = kode.trim();

    if (namaBersih.isEmpty || kodeBersih.isEmpty) {
      _errorMessage = 'Kode dan nama mata kuliah wajib diisi.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      await _repository.insert(
        MataKuliah(nama: namaBersih, kode: kodeBersih),
      );
      await loadMataKuliah();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah mata kuliah: $e';
      _state = ViewState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> ubahMataKuliah({
    required MataKuliah existing,
    required String nama,
    required String kode,
  }) async {
    final namaBersih = nama.trim();
    final kodeBersih = kode.trim();

    if (namaBersih.isEmpty || kodeBersih.isEmpty) {
      _errorMessage = 'Kode dan nama mata kuliah wajib diisi.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      await _repository.update(
        existing.copyWith(nama: namaBersih, kode: kodeBersih),
      );
      await loadMataKuliah();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah mata kuliah: $e';
      _state = ViewState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusMataKuliah(int id) async {
    _errorMessage = null;
    try {
      await _repository.delete(id);
      await loadMataKuliah();
      return true;
    } on DatabaseException catch (e) {
      if (e.isNoSuchTableError() || e.isSyntaxError()) {
        _errorMessage = 'Terjadi kesalahan basis data saat menghapus mata kuliah.';
      } else {
        _errorMessage =
            'Mata kuliah tidak bisa dihapus karena masih memiliki tugas terkait.';
      }
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal menghapus mata kuliah: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}