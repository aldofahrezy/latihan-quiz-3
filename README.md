# Latihan Kuis 3 PBP

**Peta Isi Ulang Kampus** mencatat inspeksi titik isi ulang air. Dalam simulasi 60 menit ini, lengkapi Flutter Web agar petugas dapat menambah inspeksi, membaca detail, dan menyaring titik yang perlu dicek. Django REST Framework dan SQLite sudah tersedia di starter.

Baca [lembar soal](latsol-kuis3.pdf) untuk spesifikasi dan data uji. [Kontrak API](KONTRAK-API.md) memuat bentuk request dan respons.

```sh
git clone https://github.com/aldofahrezy/latihan-quiz-3.git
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

## Mengerjakan latihan

- **A. Daftar** — Lengkapi model, GET koleksi, dan tampilan data.
- **B. Validasi** — Lengkapi aturan jumlah botol dan catatan. Nama titik dan dropdown sudah memiliki validator awal.
- **C. Simpan** — Kirim POST JSON dan muat ulang daftar setelah penyimpanan berhasil.
- **D. Detail** — Daftarkan rute, teruskan ID, dan ambil catatan dari API.
- **E. Filter** — Saring hasil GET di state daftar dengan kontrol **Perlu dicek**.

Di `backend/`, jalankan `python manage.py test`. Di `flutter_app/`, jalankan `flutter test` untuk memeriksa rute awal. Uji perilaku setiap tugas dari browser menggunakan tabel pada lembar soal.

Setelah mengerjakan latihan, buka branch [`solusi`](https://github.com/aldofahrezy/latihan-quiz-3/tree/solusi) untuk implementasi lengkap dan pembahasan.
