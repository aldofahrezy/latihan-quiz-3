# Pembahasan Latihan Kuis 3 PBP

Pada solusi **Peta Isi Ulang Kampus**, formulir mengirim inspeksi ke Django, daftar mengambil hasil terbaru setelah penyimpanan, dan halaman detail membaca catatan berdasarkan ID. Filter **Perlu dicek** memakai data daftar di memori sehingga perubahan filter tidak memicu request tambahan.

Buka [lembar soal](latsol-kuis3.pdf) dan [kontrak API](KONTRAK-API.md) untuk mencocokkan setiap keputusan dengan spesifikasi.

```sh
git clone --branch solusi https://github.com/aldofahrezy/latihan-quiz-3.git
cd latihan-quiz-3
```

## Menjalankan backend

Gunakan Python 3.10 atau lebih baru. Dari folder proyek, jalankan perintah berikut di terminal pertama.

```sh
cd backend
python -m venv .venv
```

Aktifkan virtual environment dengan `source .venv/bin/activate` di macOS/Linux atau `.\.venv\Scripts\Activate.ps1` di PowerShell. Gunakan `python3` atau `py -3` untuk membuat environment jika perintah `python` belum tersedia.

```sh
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py runserver 127.0.0.1:8000
```

Buka `http://127.0.0.1:8000/api/inspections/` untuk mengecek respons JSON. Baca [kontrak API](KONTRAK-API.md) sebelum mengubah Flutter.

## Menjalankan Flutter Web

Siapkan Flutter dengan Dart 3.8 atau lebih baru. Dari folder proyek, jalankan perintah berikut di terminal kedua.

```sh
cd flutter_app
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

Buka `http://127.0.0.1:8080/` di browser. Folder `web/` sudah tersedia. Jika alamat API berbeda, tambahkan `--dart-define=API_BASE_URL=http://127.0.0.1:8001` saat menjalankan Flutter. Berikan alamat dasar tanpa garis miring akhir.

## A. Membaca dan menampilkan daftar

[`inspection_api.dart`](flutter_app/lib/inspection_api.dart) memeriksa HTTP `200` sebelum mendekode respons UTF-8 sebagai array JSON. Setiap elemen dipetakan oleh [`Inspection.fromJson`](flutter_app/lib/inspection.dart). API menamai atribut `bottle_count`, sedangkan widget memakai properti `bottleCount`. Properti `note` bertipe `String?` karena ringkasan koleksi tidak memuat catatan.

[`list_page.dart`](flutter_app/lib/list_page.dart) menyimpan future dari GET pertama di `initState()`. Rebuild saat filter berubah memakai future yang sama. Tombol **Muat ulang** dan **Coba lagi** mengganti future supaya `FutureBuilder` menjalankan siklus pemuatan baru.

## B. Memvalidasi isian

[`form_page.dart`](flutter_app/lib/form_page.dart) memakai `GlobalKey<FormState>` untuk menjalankan semua validator. Nama titik dan catatan diperiksa setelah `trim()`. Dropdown menampilkan label tetapi menyimpan kode `ready` atau `check`. Jumlah botol diparse dengan `int.tryParse(..., radix: 10)` dan harus berada di rentang 0 sampai 250. Karena keyboard angka hanya membantu input, validator juga menangani input seperti `3.5` yang ditempel dari clipboard.

Validasi UI menghentikan POST yang isinya keliru. [Serializer DRF](backend/inspections/serializers.py) tetap menerima dan memvalidasi request dari klien lain berdasarkan aturan model sebelum menyimpan.

## C. Menyimpan dan menyegarkan daftar

`InspectionApi.create()` mengirim map dengan `jsonEncode` dan header `Content-Type: application/json`. Nilai `bottle_count` sudah berupa `int` sehingga payload mengandung angka JSON. Formulir mengunci tombol selama await. Saat request gagal, pesan ditampilkan dan controller tetap menyimpan isian.

Setelah POST menerima `201 Created`, formulir mengembalikan `true` lewat `Navigator.pop(context, true)`. Callback di daftar menunggu hasil rute dan hanya mengambil ulang data setelah menerima nilai tersebut.

```dart
final saved = await Navigator.pushNamed<bool>(context, '/new');
if (!mounted || saved != true) return;
_reload();
```

Jika pengguna kembali tanpa menyimpan, hasil rute bernilai `null`. Pemeriksaan `mounted` menjaga kode setelah `await` agar memakai state yang masih aktif.

## D. Membuka detail berdasarkan ID

[Konfigurasi rute](flutter_app/lib/main.dart) mendaftarkan daftar dan formulir di `MaterialApp.routes`. Detail didaftarkan melalui `onGenerateRoute` karena menerima argumen ID. Ketukan pada entri memanggil `Navigator.pushNamed<void>` dengan `arguments: item.id`.

[`DetailPage`](flutter_app/lib/detail_page.dart) memasukkan ID ke `GET /api/inspections/{id}/`, lalu menampilkan objek yang dikembalikan. Karena detail dibaca dengan ID, dua entri dengan nama titik yang sama tetap dapat dibedakan. Detail dengan catatan kosong menampilkan **Belum ada catatan**, sedangkan ID yang sudah tidak tersedia menghasilkan pesan berdasarkan HTTP `404`.

## E. Menyaring data tanpa GET tambahan

[Daftar](flutter_app/lib/list_page.dart) menyimpan pilihan `FilterChip` di `_needsCheckOnly`. Saat kontrol aktif, builder memilih objek dengan `condition == 'check'`. Daftar API tetap utuh sehingga melepas filter menampilkan semua entri lagi. Pilihan filter bertahan selama halaman daftar masih berada di stack, termasuk setelah kembali dari formulir dan setelah tombol **Muat ulang** mengganti future.

Daftar membedakan dua keadaan. **Belum ada inspeksi** berarti respons API kosong. **Tidak ada inspeksi yang perlu dicek** berarti API mengembalikan data, tetapi filter aktif tidak menemukan kecocokan.

## Menguji solusi

- Dari `backend/`, jalankan `python manage.py test` untuk memeriksa kontrak GET/POST, validasi server, detail, dan CORS.
- Dari `flutter_app/`, jalankan `flutter test`. Tes widget memakai respons HTTP tiruan untuk menguji alur simpan dan detail, validasi, kegagalan server, serta filter.
- Untuk memeriksa integrasi, masukkan dua data uji dari lembar soal dan bandingkan hasil di UI dengan request pada tab Network.
