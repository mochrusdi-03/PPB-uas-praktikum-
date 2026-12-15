// lib/views/tugas/tugas_list_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/tugas.dart';
import '../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../viewmodels/tugas_viewmodel.dart';
import 'tugas_form_page.dart';

class TugasListPage extends StatelessWidget {
  const TugasListPage({super.key});

  Future<void> _confirmDelete(BuildContext context, Tugas item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus tugas "${item.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || item.id == null || !context.mounted) return;
    final ok = await context.read<TugasViewModel>().hapusTugas(item.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Tugas dihapus.' : 'Gagal menghapus tugas.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tugasVm = context.watch<TugasViewModel>();
    final mkVm = context.watch<MataKuliahViewModel>();
    final formatter = DateFormat('dd MMM yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas Kuliah'),
        actions: [
          IconButton(
            tooltip: 'Reset Filter',
            icon: const Icon(Icons.filter_alt_off),
            onPressed: tugasVm.resetFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              onChanged: tugasVm.setSearchQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari judul tugas atau mata kuliah...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    value: tugasVm.selectedMataKuliahId,
                    decoration: const InputDecoration(
                      labelText: 'Mata Kuliah',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua MK'),
                      ),
                      ...mkVm.items.map(
                        (mk) => DropdownMenuItem<int?>(
                          value: mk.id,
                          child: Text(mk.nama, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: tugasVm.setFilterMataKuliah,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: tugasVm.selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                      DropdownMenuItem(
                        value: Tugas.statusBelumSelesai,
                        child: Text('Belum Selesai'),
                      ),
                      DropdownMenuItem(value: 'Terlambat', child: Text('Terlambat')),
                      DropdownMenuItem(
                        value: Tugas.statusSelesai,
                        child: Text('Selesai'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) tugasVm.setFilterStatus(val);
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildListBody(context, tugasVm, formatter),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TugasFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    TugasViewModel tugasVm,
    DateFormat formatter,
  ) {
    if (tugasVm.state == ViewState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (tugasVm.state == ViewState.error && tugasVm.items.isEmpty) {
      return Center(child: Text(tugasVm.errorMessage ?? 'Terjadi kesalahan.'));
    }
    if (tugasVm.isEmpty) {
      return const Center(child: Text('Tidak ada tugas yang sesuai.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: tugasVm.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final t = tugasVm.items[index];
        final terlambat = t.isTerlambat();
        final selesai = t.status == Tugas.statusSelesai;

        return Card(
          shape: terlambat
              ? RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.red, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: ListTile(
            leading: Checkbox(
              value: selesai,
              onChanged: (_) => context.read<TugasViewModel>().toggleStatusTugas(t),
            ),
            title: Text(
              t.judul,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: selesai ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (t.namaMataKuliah != null) Text('MK: ${t.namaMataKuliah}'),
                Text('Tenggat: ${formatter.format(t.deadline)}'),
                const SizedBox(height: 4),
                Text(
                  terlambat ? 'TERLAMBAT (${t.status})' : t.status,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: terlambat
                        ? Colors.red
                        : (selesai ? Colors.green : Colors.orange.shade800),
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TugasFormPage(existing: t),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDelete(context, t),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}