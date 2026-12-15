class MataKuliah {
  final int? id;
  final String nama;
  final String kode;

  const MataKuliah({
    this.id,
    required this.nama,
    required this.kode,
  });

  MataKuliah copyWith({
    int? id,
    String? nama,
    String? kode,
  }) {
    return MataKuliah(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama.trim(),
      'kode': kode.trim(),
    };
  }

  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      kode: map['kode'] as String,
    );
  }
}