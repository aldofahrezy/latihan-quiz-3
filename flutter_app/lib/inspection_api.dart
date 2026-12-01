import 'dart:async';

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

  Future<List<Inspection>> fetchList() async {
    // TODO(A): GET koleksi, cek status, lalu petakan array JSON.
    throw UnimplementedError('Lengkapi fetchList');
  }

  Future<Inspection> fetchDetail(int id) async {
    // TODO(D): GET detail dengan ID dan petakan objek JSON.
    throw UnimplementedError('Lengkapi fetchDetail');
  }

  Future<void> create({
    required String station,
    required String condition,
    required int bottleCount,
    required String note,
  }) async {
    // TODO(C): POST JSON dan anggap berhasil hanya setelah menerima 201.
    throw UnimplementedError('Lengkapi create');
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
