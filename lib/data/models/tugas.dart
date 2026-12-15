class Tugas {
  static const String statusBelumSelesai = 'Belum Selesai';
  static const String statusSelesai = 'Selesai';

  final int? id;
  final int mataKuliahId;
  final String? namaMataKuliah;
  final String judul;
  final String deskripsi;
  final DateTime deadline;
  final String status;

  const Tugas({
    this.id,
    required this.mataKuliahId,
    this.namaMataKuliah,
    required this.judul,
    this.deskripsi = '',
    required this.deadline,
    this.status = statusBelumSelesai,
  });

  /// Aturan bisnis: terlambat jika sudah melewati tenggat dan status belum Selesai.
  bool isTerlambat([DateTime? sekarang]) {
    final acuan = sekarang ?? DateTime.now();
    return status != statusSelesai && acuan.isAfter(deadline);
  }

  Tugas copyWith({
    int? id,
    int? mataKuliahId,
    String? namaMataKuliah,
    String? judul,
    String? deskripsi,
    DateTime? deadline,
    String? status,
  }) {
    return Tugas(
      id: id ?? this.id,
      mataKuliahId: mataKuliahId ?? this.mataKuliahId,
      namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'mata_kuliah_id': mataKuliahId,
      'judul': judul.trim(),
      'deskripsi': deskripsi.trim(),
      'deadline': deadline.toIso8601String(),
      'status': status,
    };
  }

  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: map['id'] as int?,
      mataKuliahId: map['mata_kuliah_id'] as int,
      namaMataKuliah: map['nama_mata_kuliah'] as String?,
      judul: map['judul'] as String,
      deskripsi: (map['deskripsi'] as String?) ?? '',
      deadline: DateTime.parse(map['deadline'] as String),
      status: (map['status'] as String?) ?? statusBelumSelesai,
    );
  }
}