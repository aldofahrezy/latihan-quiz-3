import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'detail_page.dart';
import 'form_page.dart';
import 'inspection_api.dart';
import 'list_page.dart';

void main() => runApp(RefillApp(api: InspectionApi(http.Client())));

class RefillApp extends StatelessWidget {
  const RefillApp({super.key, required this.api});

  final InspectionApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peta Isi Ulang Kampus',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D68)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      routes: {
        '/': (_) => ListPage(api: api),
        '/new': (_) => FormPage(api: api),
      },
      onGenerateRoute: (settings) {
        final id = settings.arguments;
        if (settings.name == '/inspection' && id is int) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => DetailPage(api: api, id: id),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
            body: const Center(child: Text('Buka kembali daftar inspeksi.')),
          ),
        );
      },
    );
  }
}
