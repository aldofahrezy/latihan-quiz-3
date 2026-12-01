import 'package:flutter/material.dart';

import 'inspection_api.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key, required this.api});

  final InspectionApi api;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  Future<void> _openForm() async {
    await Navigator.pushNamed<bool>(context, '/new');
    // TODO(C): Jika hasil rute true, muat ulang daftar.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inspeksi titik isi ulang')),
      // TODO(A): Simpan Future di State dan render daftar dengan FutureBuilder.
      // TODO(D): Buka detail dari ListTile dan teruskan ID melalui rute.
      // TODO(E): Saring data di state saat kontrol Perlu dicek aktif.
      body: const Center(child: Text('Daftar belum dihubungkan ke API.')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah inspeksi'),
      ),
    );
  }
}
