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
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _station.dispose();
    _count.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.create(
        station: _station.text.trim(),
        condition: _condition!,
        bottleCount: int.parse(_count.text.trim(), radix: 10),
        note: _note.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = requestError(error);
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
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
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Nama titik isi ulang',
                    ),
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) return 'Nama wajib diisi.';
                      if (text.runes.length > 60)
                        return 'Maksimal 60 karakter.';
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
                    onChanged: _saving ? null : (value) => _condition = value,
                    validator: (value) =>
                        value == null ? 'Pilih kondisi.' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _count,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah botol',
                    ),
                    validator: (value) {
                      final number = int.tryParse(
                        (value ?? '').trim(),
                        radix: 10,
                      );
                      if (number == null || number < 0 || number > 250) {
                        return 'Masukkan bilangan bulat 0 sampai 250.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    enabled: !_saving,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                    ),
                    validator: (value) =>
                        (value ?? '').trim().runes.length > 140
                        ? 'Maksimal 140 karakter.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  if (_error case final message?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
