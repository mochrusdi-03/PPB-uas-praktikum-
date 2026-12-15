import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/mata_kuliah_viewmodel.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'mata_kuliah/mata_kuliah_list_page.dart';
import 'tugas/tugas_form_page.dart';
import 'tugas/tugas_list_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tugasVm = context.watch<TugasViewModel>();
    final mkVm = context.watch<MataKuliahViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TugasKuliah App'),
        actions: [
          IconButton(
            tooltip: 'Mata Kuliah',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MataKuliahListPage()),
              );
              if (context.mounted) {
                context.read<TugasViewModel>().loadTugas();
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<MataKuliahViewModel>().loadMataKuliah(),
            context.read<TugasViewModel>().loadTugas(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Ringkasan Tugas Kuliah',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Mode offline aktif • ${mkVm.items.length} Mata Kuliah terdaftar',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                _SummaryCard(
                  label: 'Total Tugas',
                  value: tugasVm.totalCount.toString(),
                  color: Colors.indigo,
                  onTap: () {
                    tugasVm.resetFilters();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TugasListPage()),
                    );
                  },
                ),
                _SummaryCard(
                  label: 'Belum Selesai',
                  value: tugasVm.belumSelesaiCount.toString(),
                  color: Colors.orange,
                  onTap: () {
                    tugasVm.resetFilters();
                    tugasVm.setFilterStatus('Belum Selesai');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TugasListPage()),
                    );
                  },
                ),
                _SummaryCard(
                  label: 'Terlambat',
                  value: tugasVm.terlambatCount.toString(),
                  color: Colors.red,
                  onTap: () {
                    tugasVm.resetFilters();
                    tugasVm.setFilterStatus('Terlambat');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TugasListPage()),
                    );
                  },
                ),
                _SummaryCard(
                  label: 'Selesai',
                  value: tugasVm.selesaiCount.toString(),
                  color: Colors.green,
                  onTap: () {
                    tugasVm.resetFilters();
                    tugasVm.setFilterStatus('Selesai');
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TugasListPage()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TugasListPage()),
                );
              },
              icon: const Icon(Icons.list_alt),
              label: const Text('Lihat Semua Tugas & Filter'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MataKuliahListPage()),
                );
                if (context.mounted) {
                  context.read<TugasViewModel>().loadTugas();
                }
              },
              icon: const Icon(Icons.class_outlined),
              label: const Text('Kelola Mata Kuliah'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TugasFormPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}