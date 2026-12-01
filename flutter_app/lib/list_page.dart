import 'package:flutter/material.dart';

import 'inspection.dart';
import 'inspection_api.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key, required this.api});

  final InspectionApi api;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  late Future<List<Inspection>> _inspections;
  bool _needsCheckOnly = false;

  @override
  void initState() {
    super.initState();
    _inspections = widget.api.fetchList();
  }

  void _reload() => setState(() {
    _inspections = widget.api.fetchList();
  });

  Future<void> _openForm() async {
    final saved = await Navigator.pushNamed<bool>(context, '/new');
    if (!mounted || saved != true) return;
    _reload();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Inspeksi tersimpan.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspeksi titik isi ulang'),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilterChip(
              label: const Text('Perlu dicek'),
              selected: _needsCheckOnly,
              onSelected: (selected) => setState(() {
                _needsCheckOnly = selected;
              }),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Inspection>>(
        future: _inspections,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      requestError(snapshot.error),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          final inspections = snapshot.requireData;
          if (inspections.isEmpty) {
            return const Center(child: Text('Belum ada inspeksi.'));
          }
          final items = _needsCheckOnly
              ? inspections.where((item) => item.condition == 'check').toList()
              : inspections;
          if (items.isEmpty) {
            return const Center(
              child: Text('Tidak ada inspeksi yang perlu dicek.'),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.water_drop_outlined),
                      title: Text(item.station),
                      subtitle: Text(
                        '${item.conditionLabel} · ${item.bottleCount} botol',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed<void>(
                        context,
                        '/inspection',
                        arguments: item.id,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah inspeksi'),
      ),
    );
  }
}
