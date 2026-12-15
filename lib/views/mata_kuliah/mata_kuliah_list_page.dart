// lib/views/mata_kuliah/mata_kuliah_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/mata_kuliah.dart';
import '../../viewmodels/mata_kuliah_viewmodel.dart';
import 'mata_kuliah_form_page.dart';

class MataKuliahListPage extends StatelessWidget {
  const MataKuliahListPage({super.key});

  Future<void> _confirmDelete(BuildContext context, MataKuliah item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus mata kuliah "${item.nama}" (${item.kode})?'),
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

    final vm = context.read<MataKuliahViewModel>();
    final ok = await vm.hapusMataKuliah(item.id!);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Mata kuliah berhasil dihapus.'
              : (vm.errorMessage ?? 'Gagal menghapus mata kuliah.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MataKuliahViewModel>();

    Widget body;
    if (vm.state == ViewState.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.state == ViewState.error && vm.items.isEmpty) {
      body = Center(child: Text(vm.errorMessage ?? 'Terjadi kesalahan.'));
    } else if (vm.isEmpty) {
      body = const Center(
        child: Text('Belum ada mata kuliah. Tekan + untuk menambah.'),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: vm.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final mk = vm.items[index];
          return Card(
            child: ListTile(
              title: Text(mk.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('Kode: ${mk.kode}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MataKuliahFormPage(existing: mk),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _confirmDelete(context, mk),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Mata Kuliah')),
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MataKuliahFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}