import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:peta_isi_ulang/inspection_api.dart';
import 'package:peta_isi_ulang/main.dart';

void main() {
  testWidgets('rute daftar dan formulir dapat dibuka', (tester) async {
    final client = MockClient((_) async => http.Response('[]', 200));
    addTearDown(client.close);
    await tester.pumpWidget(RefillApp(api: InspectionApi(client)));
    await tester.pumpAndSettle();
    expect(find.text('Inspeksi titik isi ulang'), findsOneWidget);
    await tester.tap(find.text('Tambah inspeksi'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan'), findsOneWidget);
  });
}
