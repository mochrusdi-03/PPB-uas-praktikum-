// lib/views/mata_kuliah/mata_kuliah_form_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/mata_kuliah.dart';
import '../../viewmodels/mata_kuliah_viewmodel.dart';

class MataKuliahFormPage extends StatefulWidget {
  final MataKuliah? existing;

  const MataKuliahFormPage({super.key, this.existing});

  @override
  State<MataKuliahFormPage> createState() => _MataKuliahFormPageState();
}

class _MataKuliahFormPageState extends State<MataKuliahFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kodeCtrl;
  late final TextEditingController _namaCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _kodeCtrl = TextEditingController(text: widget.existing?.kode ?? '');
    _namaCtrl = TextEditingController(text: widget.existing?.nama ?? '');
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final vm = context.read<MataKuliahViewModel>();
    final ok = widget.existing == null
        ? await vm.tambahMataKuliah(nama: _namaCtrl.text, kode: _kodeCtrl.text)
        : await vm.ubahMataKuliah(
            existing: widget.existing!,
            nama: _namaCtrl.text,
            kode: _kodeCtrl.text,
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Gagal menyimpan data.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Mata Kuliah' : 'Tambah Mata Kuliah'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _kodeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kode Mata Kuliah',
                  hintText: 'Contoh: TRPL-204',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Kode wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Mata Kuliah',
                  hintText: 'Contoh: Pemrograman Perangkat Bergerak',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _simpan,
                  child: Text(_isSaving ? 'Menyimpan...' : 'Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}