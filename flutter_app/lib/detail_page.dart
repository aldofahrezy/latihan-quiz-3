import 'package:flutter/material.dart';

import 'inspection.dart';
import 'inspection_api.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.api, required this.id});

  final InspectionApi api;
  final int id;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Inspection> _inspection;

  @override
  void initState() {
    super.initState();
    _inspection = widget.api.fetchDetail(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail inspeksi')),
      body: FutureBuilder<Inspection>(
        future: _inspection,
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
                      onPressed: () => setState(() {
                        _inspection = widget.api.fetchDetail(widget.id);
                      }),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          final inspection = snapshot.requireData;
          final note = inspection.note ?? '';
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    inspection.station,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text('Kondisi: ${inspection.conditionLabel}'),
                  Text('Jumlah botol: ${inspection.bottleCount}'),
                  const SizedBox(height: 24),
                  Text(
                    'Catatan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(note.isEmpty ? 'Belum ada catatan.' : note),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
