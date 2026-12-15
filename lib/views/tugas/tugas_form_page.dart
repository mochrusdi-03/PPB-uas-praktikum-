// lib/views/tugas/tugas_form_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/tugas.dart';
import '../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../viewmodels/tugas_viewmodel.dart';

class TugasFormPage extends StatefulWidget {
  final Tugas? existing;

  const TugasFormPage({super.key, this.existing});

  @override
  State<TugasFormPage> createState() => _TugasFormPageState();
}

class _TugasFormPageState extends State<TugasFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _deskripsiCtrl;
  int? _selectedMkId;
  late DateTime _deadline;
  late String _status;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _judulCtrl = TextEditingController(text: ex?.judul ?? '');
    _deskripsiCtrl = TextEditingController(text: ex?.deskripsi ?? '');
    _selectedMkId = ex?.mataKuliahId;
    _deadline = ex?.deadline ?? DateTime.now().add(const Duration(days: 2));
    _status = ex?.status ?? Tugas.statusBelumSelesai;
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null) return;

    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMkId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mata kuliah terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final vm = context.read<TugasViewModel>();

    final ok = widget.existing == null
        ? await vm.tambahTugas(
            mataKuliahId: _selectedMkId!,
            judul: _judulCtrl.text,
            deskripsi: _deskripsiCtrl.text,
            deadline: _deadline,
            status: _status,
          )
        : await vm.ubahTugas(
            existing: widget.existing!,
            mataKuliahId: _selectedMkId!,
            judul: _judulCtrl.text,
            deskripsi: _deskripsiCtrl.text,
            deadline: _deadline,
            status: _status,
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Gagal menyimpan tugas.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mkList = context.watch<MataKuliahViewModel>().items;
    final formatter = DateFormat('dd MMM yyyy HH:mm');
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Tugas' : 'Tambah Tugas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<int>(
                value: _selectedMkId,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                  border: OutlineInputBorder(),
                ),
                items: mkList
                    .map(
                      (mk) => DropdownMenuItem<int>(
                        value: mk.id,
                        child: Text('${mk.kode} - ${mk.nama}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedMkId = v),
                validator: (v) => v == null ? 'Mata kuliah wajib dipilih' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _judulCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Tugas',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskripsiCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (Opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                title: const Text('Tenggat Waktu'),
                subtitle: Text(formatter.format(_deadline)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDeadline,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: Tugas.statusBelumSelesai,
                    child: Text('Belum Selesai'),
                  ),
                  DropdownMenuItem(
                    value: Tugas.statusSelesai,
                    child: Text('Selesai'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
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