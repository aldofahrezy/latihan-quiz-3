import 'package:flutter/material.dart';

import 'inspection_api.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, required this.api});

  final InspectionApi api;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<FormState>();
  final _station = TextEditingController();
  final _count = TextEditingController();
  final _note = TextEditingController();
  String? _condition;

  @override
  void dispose() {
    _station.dispose();
    _count.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    // TODO(C): Kirim isian, tangani kegagalan, dan kembalikan true jika tersimpan.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pengiriman kondisi ${_condition ?? "-"} belum dihubungkan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah inspeksi')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _station,
                  decoration: const InputDecoration(
                    labelText: 'Nama titik isi ulang',
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return 'Nama wajib diisi.';
                    if (text.runes.length > 60) return 'Maksimal 60 karakter.';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Kondisi'),
                  items: const [
                    DropdownMenuItem(
                      value: 'ready',
                      child: Text('Siap dipakai'),
                    ),
                    DropdownMenuItem(
                      value: 'check',
                      child: Text('Perlu dicek'),
                    ),
                  ],
                  onChanged: (value) => _condition = value,
                  validator: (value) => value == null ? 'Pilih kondisi.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _count,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah botol'),
                  // TODO(B): Validasi bilangan bulat dari 0 sampai 250.
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _note,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                  ),
                  // TODO(B): Validasi panjang catatan opsional.
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _submit, child: const Text('Simpan')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
