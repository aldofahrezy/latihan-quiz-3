import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:peta_isi_ulang/inspection_api.dart';
import 'package:peta_isi_ulang/main.dart';

void main() {
  Future<void> openForm(WidgetTester tester) async {
    await tester.tap(find.text('Tambah inspeksi'));
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(WidgetTester tester, {String count = '12'}) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Gedung Sains');
    await tester.tap(find.text('Kondisi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Siap dipakai').last);
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(1), count);
    await tester.enterText(fields.at(2), 'Letaknya dekat lift.');
  }

  testWidgets('POST berhasil, daftar dimuat ulang, detail dibaca dari API', (
    tester,
  ) async {
    var gets = 0;
    var posts = 0;
    var detailGets = 0;
    Map<String, dynamic>? stored;
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        posts++;
        expect(request.url.path, '/api/inspections/');
        expect(request.headers['content-type'], contains('application/json'));
        expect(jsonDecode(request.body), {
          'station': 'Gedung Sains',
          'condition': 'ready',
          'bottle_count': 12,
          'note': 'Letaknya dekat lift.',
        });
        stored = {'id': 7, ...jsonDecode(request.body) as Map<String, dynamic>};
        return http.Response(jsonEncode(stored), 201);
      }
      if (request.url.path == '/api/inspections/7/') {
        detailGets++;
        return http.Response(jsonEncode(stored), 200);
      }
      gets++;
      return http.Response(
        jsonEncode([
          if (stored != null) {...stored!}..remove('note'),
        ]),
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(RefillApp(api: InspectionApi(client)));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada inspeksi.'), findsOneWidget);
    expect(gets, 1);
    await openForm(tester);
    await fillForm(tester);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(posts, 1);
    expect(gets, 2);
    await tester.tap(find.text('Gedung Sains'));
    await tester.pumpAndSettle();
    expect(detailGets, 1);
    expect(find.text('Letaknya dekat lift.'), findsOneWidget);
  });

  testWidgets('input di luar batas ditolak sebelum POST', (tester) async {
    var posts = 0;
    final client = MockClient((request) async {
      if (request.method == 'POST') posts++;
      return http.Response('[]', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(RefillApp(api: InspectionApi(client)));
    await tester.pumpAndSettle();
    await openForm(tester);
    await fillForm(tester, count: '251');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan bilangan bulat 0 sampai 250.'), findsOneWidget);
    expect(posts, 0);
  });

  testWidgets('POST 400 tetap pada formulir dan mempertahankan isian', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.method == 'POST') return http.Response('{}', 400);
      return http.Response('[]', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(RefillApp(api: InspectionApi(client)));
    await tester.pumpAndSettle();
    await openForm(tester);
    await fillForm(tester);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 400'), findsOneWidget);
    expect(find.text('Gedung Sains'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('daftar menawarkan percobaan ulang saat server gagal', (
    tester,
  ) async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      return requests == 1
          ? http.Response('{}', 500)
          : http.Response('[]', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(RefillApp(api: InspectionApi(client)));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 500'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada inspeksi.'), findsOneWidget);
    expect(requests, 2);
  });

  testWidgets('filter memakai hasil GET dan tetap aktif setelah muat ulang', (
    tester,
  ) async {
    var gets = 0;
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      gets++;
      final payload = [
        {
          'id': 1,
          'station': 'Lobi Perpustakaan',
          'condition': 'ready',
          'bottle_count': 250,
        },
        if (gets == 1)
          {
            'id': 2,
            'station': 'Selasar Teknik',
            'condition': 'check',
            'bottle_count': 0,
          },
      ];
      return http.Response(jsonEncode(payload), 200);
    });
    addTearDown(client.close);

    final filter = find.widgetWithText(FilterChip, 'Perlu dicek');
    await tester.pumpWidget(RefillApp(api: InspectionApi(client)));
    await tester.pumpAndSettle();
    expect(find.text('Lobi Perpustakaan'), findsOneWidget);
    expect(find.text('Selasar Teknik'), findsOneWidget);

    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(find.text('Lobi Perpustakaan'), findsNothing);
    expect(find.text('Selasar Teknik'), findsOneWidget);
    expect(gets, 1);

    await tester.tap(find.byTooltip('Muat ulang'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(filter).selected, isTrue);
    expect(find.text('Tidak ada inspeksi yang perlu dicek.'), findsOneWidget);
    expect(gets, 2);

    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(find.text('Lobi Perpustakaan'), findsOneWidget);
    expect(gets, 2);
  });
}
