import 'package:flutter/foundation.dart';
import '../data/models/tugas.dart';
import '../data/repositories/tugas_repository.dart';
import 'mata_kuliah_viewmodel.dart';

class TugasViewModel extends ChangeNotifier {
  final TugasRepository _repository;

  TugasViewModel({TugasRepository? repository})
      : _repository = repository ?? TugasRepository();

  ViewState _state = ViewState.initial;
  List<Tugas> _allTugas = [];
  List<Tugas> _filteredTugas = [];
  String? _errorMessage;

  int? _selectedMataKuliahId;
  String _selectedStatus = 'Semua';
  String _searchQuery = '';

  ViewState get state => _state;
  List<Tugas> get items => List.unmodifiable(_filteredTugas);
  String? get errorMessage => _errorMessage;
  int? get selectedMataKuliahId => _selectedMataKuliahId;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;
  bool get isEmpty => _state == ViewState.success && _filteredTugas.isEmpty;

  int get totalCount => _allTugas.length;
  int get selesaiCount =>
      _allTugas.where((t) => t.status == Tugas.statusSelesai).length;
  int get belumSelesaiCount =>
      _allTugas.where((t) => t.status != Tugas.statusSelesai).length;
  int get terlambatCount => _allTugas.where((t) => t.isTerlambat()).length;

  Future<void> loadTugas() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTugas = await _repository.getAll();
      _applyFilterAndSearch();
      _state = ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar tugas: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  void setFilterMataKuliah(int? mataKuliahId) {
    _selectedMataKuliahId = mataKuliahId;
    _applyFilterAndSearch();
    notifyListeners();
  }

  void setFilterStatus(String status) {
    _selectedStatus = status;
    _applyFilterAndSearch();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilterAndSearch();
    notifyListeners();
  }

  void resetFilters() {
    _selectedMataKuliahId = null;
    _selectedStatus = 'Semua';
    _searchQuery = '';
    _applyFilterAndSearch();
    notifyListeners();
  }

  void _applyFilterAndSearch() {
    final q = _searchQuery.trim().toLowerCase();
    _filteredTugas = _allTugas.where((t) {
      final matchMk =
          _selectedMataKuliahId == null || t.mataKuliahId == _selectedMataKuliahId;

      final matchStatus = switch (_selectedStatus) {
        'Semua' => true,
        'Terlambat' => t.isTerlambat(),
        _ => t.status == _selectedStatus,
      };

      final matchQuery = q.isEmpty ||
          t.judul.toLowerCase().contains(q) ||
          (t.namaMataKuliah?.toLowerCase().contains(q) ?? false);

      return matchMk && matchStatus && matchQuery;
    }).toList();
  }

  Future<bool> tambahTugas({
    required int mataKuliahId,
    required String judul,
    String deskripsi = '',
    required DateTime deadline,
    String status = Tugas.statusBelumSelesai,
  }) async {
    if (judul.trim().isEmpty) {
      _errorMessage = 'Judul tugas wajib diisi.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      await _repository.insert(
        Tugas(
          mataKuliahId: mataKuliahId,
          judul: judul.trim(),
          deskripsi: deskripsi.trim(),
          deadline: deadline,
          status: status,
        ),
      );
      await loadTugas();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah tugas: $e';
      _state = ViewState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> ubahTugas({
    required Tugas existing,
    required int mataKuliahId,
    required String judul,
    String deskripsi = '',
    required DateTime deadline,
    required String status,
  }) async {
    if (judul.trim().isEmpty) {
      _errorMessage = 'Judul tugas wajib diisi.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      await _repository.update(
        existing.copyWith(
          mataKuliahId: mataKuliahId,
          judul: judul.trim(),
          deskripsi: deskripsi.trim(),
          deadline: deadline,
          status: status,
        ),
      );
      await loadTugas();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah tugas: $e';
      _state = ViewState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleStatusTugas(Tugas tugas) async {
    final nextStatus = tugas.status == Tugas.statusSelesai
        ? Tugas.statusBelumSelesai
        : Tugas.statusSelesai;

    return ubahTugas(
      existing: tugas,
      mataKuliahId: tugas.mataKuliahId,
      judul: tugas.judul,
      deskripsi: tugas.deskripsi,
      deadline: tugas.deadline,
      status: nextStatus,
    );
  }

  Future<bool> hapusTugas(int id) async {
    _errorMessage = null;
    try {
      await _repository.delete(id);
      await loadTugas();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus tugas: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}