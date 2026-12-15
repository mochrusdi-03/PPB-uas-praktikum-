# TugasKuliah App (Offline Flutter App)

Aplikasi Flutter offline untuk mahasiswa yang ingin memantau tenggat tugas kuliah. Seluruh fitur utama berjalan tanpa koneksi internet (**mode pesawat**), mulai dari membuka aplikasi, mengelola data mata kuliah dan tugas, hingga data tetap tersimpan setelah aplikasi ditutup paksa dan dibuka kembali.

* **Pilihan Produk:** B — Pengelola Tugas Kuliah
* **Nama Produk:** TugasKuliah App
* **Platform Utama:** Android & Linux Desktop (SQLite lokal)
* **Repositori:** https://github.com/mochrusdi-03/PPB-uas-praktikum-

---

## 👥 Anggota Kelompok

| No | Nama Lengkap | NIM | Kelas | Kontribusi Spesifik |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Moch Rusdi | 362558302140 | TRPL 2C | Model, `DatabaseHelper` (SQLite), Repository, Tes Otomatis, Dokumentasi |
| 2 | Yudista Aprilio F. | 362558302047 | TRPL 2C | ViewModel & State Management (`Provider` / `ChangeNotifier`) |
| 3 | Hafizh Alif K. | 362558302147 | TRPL 2C | UI Mata Kuliah (List, Form, Navigasi, Konfirmasi Hapus) |
| 4 | Ichwan Ar Raffy | 362558302100 | TRPL 2C | UI Tugas, Filter/Pencarian, Penanda Terlambat, Ringkasan |

---

## 🚀 Cara Menjalankan Proyek & Tes

### Prasyarat
* Flutter SDK (stabil, teruji pada Flutter `3.47.7` / Dart `^3.13.5`)
* Perangkat Android / Emulator Android / Linux Desktop
* Tidak memerlukan koneksi internet saat aplikasi dijalankan

### Menjalankan Aplikasi
```bash
flutter pub get
flutter run
```

*(Untuk menjalankan langsung di Linux Desktop:)*
```bash
flutter run -d linux
```

### Menjalankan Pengujian Otomatis
```bash
flutter test -r expanded
```

---

## 🏗️ Arsitektur (MVVM Berlapis)

Aplikasi menerapkan pola **Model–View–ViewModel (MVVM)** dengan pemisahan tanggung jawab di setiap lapisan:

```text
┌─────────────────────────────────────────────────────────────┐
│                         VIEW (UI)                           │
│  Widget menampilkan state & meneruskan aksi pengguna        │
│  (HomePage, MataKuliahListPage, TugasListPage, Form, dll.)  │
└───────────────────────────┬─────────────────────────────────┘
                            │ memanggil method / membaca state
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  VIEWMODEL (Provider)                       │
│  ChangeNotifier: mengelola state loading/error/data,        │
│  filter, pencarian, ringkasan                               │
└───────────────────────────┬─────────────────────────────────┘
                            │ memanggil CRUD
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    REPOSITORY (Data)                        │
│  Query SQLite terpusat: insert, getAll, update, delete      │
│  + validasi relasi (ON DELETE RESTRICT)                     │
└───────────────────────────┬─────────────────────────────────┘
                            │ query / eksekusi SQL
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                 SQLITE (sqflite lokal)                      │
│  DatabaseHelper — tabel mata_kuliah & tugas                 │
└─────────────────────────────────────────────────────────────┘
```

### Alur Data Contoh (Tombol Simpan → Daftar Diperbarui)
1. Pengguna mengisi form pada `TugasFormPage` (View) lalu menekan tombol **Simpan**.
2. View memanggil `context.read<TugasViewModel>().tambahTugas(...)`.
3. `TugasViewModel` memvalidasi input dan memanggil `TugasRepository.insert(tugas)`.
4. `TugasRepository` mengambil koneksi dari `DatabaseHelper.instance.database` dan menjalankan `db.insert('tugas', ...)`.
5. Setelah penyimpanan berhasil, `TugasViewModel` memanggil `loadTugas()` untuk membaca ulang daftar terbaru, menghitung ulang filter & ringkasan, lalu memanggil `notifyListeners()`.
6. Widget pada `TugasListPage` dan `HomePage` yang mendengarkan perubahan lewat `context.watch<TugasViewModel>()` otomatis melakukan *rebuild* dan menampilkan data terbaru.

---

## 🗄️ Skema Database & Relasi

* **Nama Database:** `tugas_kuliah.db` (SQLite melalui `sqflite` & `sqflite_common_ffi`)
* **Konfigurasi Integritas:** `PRAGMA foreign_keys = ON` diaktifkan pada callback `onConfigure`.

### 1. Tabel `mata_kuliah` (Tabel Induk)
| Kolom | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `nama` | `TEXT` | Nama mata kuliah (`NOT NULL`) |
| `kode` | `TEXT` | Kode mata kuliah (`NOT NULL`) |

### 2. Tabel `tugas` (Tabel Anak)
| Kolom | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `mata_kuliah_id` | `INTEGER` | `FOREIGN KEY` → `mata_kuliah(id)`, `NOT NULL` |
| `judul` | `TEXT` | Judul tugas (`NOT NULL`) |
| `deskripsi` | `TEXT` | Deskripsi tugas (opsional) |
| `deadline` | `TEXT` | Tenggat waktu (format ISO 8601) |
| `status` | `TEXT` | `Belum Selesai` atau `Selesai` (`NOT NULL`) |

### Relasi & Integritas Data
* **Relasi One-to-Many (`1 : N`):** Satu `mata_kuliah` dapat memiliki banyak `tugas`.
* **Aturan Penghapusan (`ON DELETE RESTRICT`):** Mata kuliah yang masih memiliki tugas terkait tidak dapat dihapus. SQLite akan melempar `DatabaseException` yang ditangani oleh `MataKuliahViewModel` untuk menampilkan pesan peringatan kepada pengguna.

### Aturan Bisnis Produk
Tugas ditandai **Terlambat** (`isTerlambat == true`) apabila:
1. Waktu saat ini melewati `deadline` (`DateTime.now().isAfter(deadline)`), **DAN**
2. Status tugas masih `'Belum Selesai'` (`status != 'Selesai'`).

Tugas yang sudah berstatus `'Selesai'` tidak ditandai terlambat meskipun melewati tenggat waktu.

---

## 🧪 Pengujian Otomatis

Pengujian dijalankan menggunakan perintah `flutter test -r expanded` dan mencakup 5 kasus uji pada 2 berkas:

1. **`test/tugas_business_rule_test.dart`**
   * Mengembalikan `true` jika melewati tenggat dan status `Belum Selesai`.
   * Mengembalikan `false` jika melewati tenggat tetapi status `Selesai`.
   * Mengembalikan `false` jika belum melewati tenggat.
2. **`test/database_persistence_test.dart`**
   * Menyimpan data `mata_kuliah` dan `tugas` ke SQLite lalu membacanya kembali beserta hasil `INNER JOIN`.
   * Menolak penghapusan `mata_kuliah` yang masih memiliki `tugas` (`ON DELETE RESTRICT` melempar `DatabaseException`).

---

## 📝 Hasil Uji Manual

*(Lengkapi kolom **Status** dengan `[x]` setelah pengujian dilakukan langsung pada perangkat/emulator dalam mode pesawat.)*

| No | Skenario | Langkah Singkat | Hasil yang Diharapkan | Status |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Tambah Mata Kuliah | Buka Kelola Mata Kuliah, isi kode & nama MK, tekan Simpan | Data MK tersimpan dan tampil di daftar | `[ ]` |
| 2 | Ubah Mata Kuliah | Tekan ikon edit pada MK, ubah data, tekan Simpan | Perubahan data MK langsung diperbarui | `[ ]` |
| 3 | Tambah Tugas | Tekan Tambah Tugas, pilih MK, isi judul & tenggat, tekan Simpan | Tugas muncul di daftar & angka ringkasan bertambah | `[ ]` |
| 4 | Ubah Tugas | Ubah judul/tenggat atau centang status menjadi `Selesai` | Status tugas berubah & ringkasan ikut menyesuaikan | `[ ]` |
| 5 | Hapus Tugas | Tekan ikon hapus pada tugas lalu konfirmasi di dialog | Tugas terhapus dari daftar | `[ ]` |
| 6 | Tolak Hapus MK Berisi Tugas | Hapus MK yang masih memiliki minimal 1 tugas lalu konfirmasi | Muncul pesan error penolakan, data MK tetap ada | `[ ]` |
| 7 | Hapus MK Kosong | Hapus MK yang tidak memiliki tugas lalu konfirmasi | Data MK berhasil dihapus | `[ ]` |
| 8 | Filter Status & MK | Pilih filter berdasarkan Mata Kuliah atau Status (`Belum Selesai`, `Terlambat`, `Selesai`) | Daftar tugas menyesuaikan kriteria filter | `[ ]` |
| 9 | Pencarian Judul | Ketik kata kunci pada kolom pencarian di halaman daftar tugas | Hanya tugas yang cocok dengan kata kunci yang tampil | `[ ]` |
| 10 | Penanda Terlambat | Buat tugas dengan tenggat waktu kemarin dan status `Belum Selesai` | Kartu tugas ditandai merah dengan label `TERLAMBAT` | `[ ]` |
| 11 | Penggunaan Mode Pesawat | Aktifkan mode pesawat, buka aplikasi, dan lakukan CRUD lengkap | Seluruh fitur berjalan normal tanpa koneksi internet | `[ ]` |
| 12 | Persistensi Force Close | Tambah data, tutup paksa (*force close*) aplikasi, lalu buka ulang | Seluruh data mata kuliah dan tugas tetap tersimpan | `[ ]` |

---

## 📁 Struktur Proyek

```text
lib/
├── main.dart
├── data/
│   ├── database_helper.dart
│   ├── models/
│   │   ├── mata_kuliah.dart
│   │   └── tugas.dart
│   └── repositories/
│       ├── mata_kuliah_repository.dart
│       └── tugas_repository.dart
├── viewmodels/
│   ├── mata_kuliah_viewmodel.dart
│   └── tugas_viewmodel.dart
└── views/
    ├── home_page.dart
    ├── mata_kuliah/
    │   ├── mata_kuliah_form_page.dart
    │   └── mata_kuliah_list_page.dart
    └── tugas/
        ├── tugas_form_page.dart
        └── tugas_list_page.dart
test/
├── tugas_business_rule_test.dart
└── database_persistence_test.dart
```

---

## 📌 Catatan Pengembangan
* Seluruh data disimpan secara lokal di perangkat menggunakan SQLite.
* Tidak menggunakan API jarak jauh, autentikasi daring, maupun sinkronisasi cloud.
* Data contoh yang digunakan selama pengujian dan video demonstrasi bersifat fiktif.