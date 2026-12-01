import 'package:flutter/material.dart';

import 'inspection_api.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.api, required this.id});

  final InspectionApi api;
  final int id;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail inspeksi')),
      // TODO(D): Panggil API dengan widget.id dan tampilkan hasil, loading, atau error.
      body: Center(child: Text('ID inspeksi ${widget.id}')),
    );
  }
}
