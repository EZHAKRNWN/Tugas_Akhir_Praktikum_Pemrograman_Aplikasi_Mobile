# SmartFix Praktikum

Aplikasi inventaris & perbaikan smartphone — **versi sederhana tanpa backend**,
dibuat untuk Proyek Akhir Praktikum Pemrograman Aplikasi Mobile.

Dibuat oleh: **Hanggara Winasis (124240125)**

## Yang berbeda dari SmartFix teori

| SmartFix teori | SmartFix Praktikum (proyek ini) |
|---|---|
| Backend Laravel + Sanctum + MySQL/SQLite | **Tidak ada backend.** Data di Hive (lokal) |
| Login lewat API + token | Login hardcoded + SharedPreferences |
| Blockchain (ledger server) | **Dipotong** — tidak ada di syarat praktikum |
| AI Groq (Vision + chat, butuh API key) | **Dipotong**, diganti Panduan Diagnosa lokal (aturan if-else, tanpa key) |
| Minigame sensor gyro | **Dipotong** |
| Biometrik | **Dipotong** |
| Kurs per tiket (repair screen) | Kurs jadi layar sendiri (Alat → Konverter Kurs), tetap via API publik |
| Kategori aplikasi vs seeder berbeda | Diseragamkan: LCD, Baterai, Flexible Charger, Kamera, IC Power |

## Cara menjalankan

```bash
flutter pub get
flutter run
```

Akun demo:

- Username: `teknisi`
- Kata sandi: `smartfix123`

Data demo (12 part, 3 tiket) otomatis di-seed ke Hive saat pertama kali dibuka.
Menghapus data aplikasi / uninstall akan mengembalikan data demo.

## Alur yang bisa didemokan

1. Login (`teknisi` / `smartfix123`) → masuk Dasbor.
2. Dasbor: cari part, filter kategori, lihat statistik (GridView).
3. Ketuk part → Detail (Stack + SingleChildScrollView) → hapus part.
4. Tombol `+` → Tambah Part → kembali, daftar bertambah.
5. Tab Perbaikan → Buat Tiket → pilih part & jumlah → simpan.
6. Tiket Menunggu → Mulai Kerjakan → Selesaikan → stok part terpotong
   (coba tiket dengan jumlah melebihi stok: penyelesaian ditolak).
7. Tab Alat → Konverter Kurs: ubah jumlah Rp, ganti mata uang (HTTP live,
   atau Kurs Cadangan kalau offline).
8. Tab Alat → Peta Gudang: ketuk marker gudang, lihat jarak dari lokasimu.
9. Tab Alat → Panduan Diagnosa: pilih gejala, ikuti langkahnya.
10. Tab Profil: statistik dari Hive, toggle notifikasi, logout
    (kembali ke login, tidak bisa back ke Dasbor).

## Push Notification (FCM) — baca ini sebelum demo push

Kode push sudah lengkap di `lib/services/push_notification_service.dart`
dan dipanggil dari `main.dart` secara aman (try/catch).

**Tetapi:** file `android/app/google-services.json` di proyek ini adalah
**PLACEHOLDER** (isinya nilai dummy, ada komentarnya di dalam file).
Push **belum bisa masuk** sampai file itu diganti dengan file asli:

1. Buka [Firebase Console](https://console.firebase.google.com) → buat proyek
   (gratis) → Add app → Android.
2. Package name: `id.hanggara.smartfix_praktikum`
3. Download `google-services.json` asli, timpa file placeholder di
   `android/app/google-services.json`.
4. Jalankan ulang aplikasi, buka Profil, salin token FCM yang tampil.
5. Firebase Console → Cloud Messaging → Send test message → tempel token.

Tanpa file asli, aplikasi **tetap jalan normal**; Profil akan menampilkan
"Push Notification (FCM): Belum dikonfigurasi" — itu status yang jujur,
bukan error. Notifikasi lokal (stok menipis, tiket selesai, dan pengingat
sekitar satu jam setelah tiket baru dibuat) tetap jalan tanpa Firebase.
Pengingat tiket dibatalkan jika tiket mulai dikerjakan atau dibatalkan, dan
pengaturan notifikasi lokal di Profil juga mengatur pengingat terjadwal.

## Struktur lib

```
lib/
  main.dart                 MaterialApp, tema, init Hive + notifikasi + FCM
  main_layout.dart          BottomNavigationBar (4 tab)
  models/
    base_model.dart         abstract BaseModel, ItemInventaris, Repository
    part.dart               Part (+ adapter Hive), KategoriPart
    work_order.dart         WorkOrder, WorkOrderItem (+ adapter Hive)
    user.dart               abstract Pengguna, Teknisi
  services/
    hive_service.dart       init Hive, seed data, Part/WorkOrderRepository
    session_service.dart    SharedPreferences (login & pengaturan)
    currency_service.dart   HTTP kurs (http, Future, JSON)
    notification_service.dart  Notifikasi lokal
    push_notification_service.dart  FCM (lihat bagian push di atas)
    location_service.dart   Geolocator + daftar gudang DIY
  screens/                  login, dashboard, part_detail, add_part,
                            repair, add_work_order, tools, currency,
                            timezone, map, diagnosis, profile
  widgets/part_card.dart    PartCard + StatCard (StatelessWidget)
  utils/format.dart         formatRupiah, formatTanggal
```

## Batasan yang perlu diketahui

- Data hanya tersimpan di perangkat (Hive). Tidak ada sinkronisasi
  antar perangkat dan tidak ada akun multi-user di server — itu
  konsekuensi sengaja dari menghilangkan backend.
- Kurs live butuh internet; offline dipakai kurs cadangan (diberi label).
- Peta butuh internet untuk tile OpenStreetMap; GPS butuh izin lokasi.
- APK tidak bisa di-build di mesin tanpa Android SDK; jalankan
  `flutter run` di mesin yang sudah terpasang Android SDK / emulator.

## Daftar cek syarat praktikum

Lihat `SYARAT_PRAKTIKUM.md` — tiap syarat dipetakan ke file dan
class/function yang memenuhinya.
