# Kontrak API Peta Isi Ulang Kampus

Alamat dasar adalah `http://127.0.0.1:8000`. Sertakan garis miring akhir pada semua endpoint. API latihan mengembalikan JSON dan tidak memerlukan login. Basis data baru berisi daftar kosong.

| Metode dan path | Status berhasil | Isi respons |
| --- | --- | --- |
| `GET /api/inspections/` | `200 OK` | Array ringkasan, urut dari ID terbaru. |
| `POST /api/inspections/` | `201 Created` | Objek baru dengan ID dan catatan. |
| `GET /api/inspections/{id}/` | `200 OK` | Objek lengkap. ID yang tidak terdaftar menghasilkan `404`. |

Body POST dengan header `Content-Type: application/json`:

```json
{"station":"Gedung Sains","condition":"ready","bottle_count":12,"note":"Dekat lift."}
```

| Atribut | Kontrak |
| --- | --- |
| `id` | Bilangan bulat yang dibuat server. |
| `station` | Teks wajib yang berisi 1–60 karakter setelah trim. |
| `condition` | `ready` untuk siap dipakai atau `check` untuk perlu dicek. |
| `bottle_count` | Angka JSON bulat dari 0 sampai 250, inklusif. |
| `note` | Teks opsional maksimal 140 karakter setelah trim. Nilai yang tidak dikirim dikembalikan sebagai `""` pada detail. |

Contoh GET daftar setelah satu POST berhasil:

```json
[{"id":7,"station":"Gedung Sains","condition":"ready","bottle_count":12}]
```

Contoh GET detail untuk ID 7:

```json
{"id":7,"station":"Gedung Sains","condition":"ready","bottle_count":12,"note":"Dekat lift."}
```

Respons `400 Bad Request` menyertakan pesan per atribut, misalnya `{"bottle_count":["A valid integer is required."]}`. Gunakan status HTTP dan nama atribut saat mendiagnosis respons. Teks pesan dapat berubah mengikuti versi pustaka.

Backend lokal mengizinkan origin `http://127.0.0.1:8080` dan `http://localhost:8080`. Jika port Flutter berubah, sesuaikan origin di `backend/config/settings.py`.
