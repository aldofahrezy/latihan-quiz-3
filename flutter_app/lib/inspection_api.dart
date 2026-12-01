import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'inspection.dart';

class InspectionApi {
  InspectionApi(this.client);

  final http.Client client;
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );
  static const timeout = Duration(seconds: 8);

  Uri _url([int? id]) {
    final path = id == null ? '/api/inspections/' : '/api/inspections/$id/';
    return Uri.parse('$baseUrl$path');
  }

  Future<List<Inspection>> fetchList() async {
    final response = await client.get(_url()).timeout(timeout);
    _requireStatus(response, 200);
    final rows = _decode(response) as List<dynamic>;
    return rows
        .map((row) => Inspection.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Inspection> fetchDetail(int id) async {
    final response = await client.get(_url(id)).timeout(timeout);
    _requireStatus(response, 200);
    return Inspection.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<void> create({
    required String station,
    required String condition,
    required int bottleCount,
    required String note,
  }) async {
    final response = await client
        .post(
          _url(),
          headers: {'Content-Type': 'application/json; charset=utf-8'},
          body: jsonEncode({
            'station': station,
            'condition': condition,
            'bottle_count': bottleCount,
            'note': note,
          }),
        )
        .timeout(timeout);
    _requireStatus(response, 201);
  }

  Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  void _requireStatus(http.Response response, int expected) {
    if (response.statusCode == expected) return;
    final message = switch (response.statusCode) {
      400 => 'Server menolak data (HTTP 400). Cek kembali isian.',
      404 => 'Data atau alamat API tidak ditemukan (HTTP 404).',
      _ => 'API mengembalikan HTTP ${response.statusCode}.',
    };
    throw ApiFailure(message);
  }
}

class ApiFailure implements Exception {
  const ApiFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

String requestError(Object? error) => switch (error) {
  ApiFailure(:final message) => message,
  TimeoutException() => 'Waktu tunggu habis. Cek daftar sebelum mencoba lagi.',
  http.ClientException() => 'Koneksi gagal. Periksa server dan origin web.',
  FormatException() || TypeError() => 'Format respons API tidak sesuai.',
  _ => 'Terjadi kesalahan saat menghubungi API.',
};
