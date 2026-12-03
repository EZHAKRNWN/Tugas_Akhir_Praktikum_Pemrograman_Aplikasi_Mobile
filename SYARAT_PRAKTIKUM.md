# Daftar Cek Syarat Praktikum — SmartFix Praktikum

## OOP

| Syarat | Bukti |
|---|---|
| Class & object | `Part`, `WorkOrder`, `WorkOrderItem`, `Teknisi`, `Gudang` — `lib/models/` |
| Constructor | `Part({...})`, `Part.create({...})`, `WorkOrder.create({...})`, `Teknisi({...})` |
| Encapsulation | `Part._stock` / `Part._price` privat; setter menolak nilai negatif (`lib/models/part.dart`) |
| Inheritance | `Part extends ItemInventaris extends BaseModel`; `Teknisi extends Pengguna`; `PartRepository extends Repository<Part>` |
| Polymorphism | `hitungNilaiTotal()` / `ringkasan()` / `toJson()` di-override berbeda oleh `Part` dan `WorkOrder`; `Teknisi.sapaan()` override `Pengguna.sapaan()` |
| Abstraction | `BaseModel`, `ItemInventaris`, `Pengguna`, `Repository<T>` — `lib/models/base_model.dart`, `lib/models/user.dart` |

## Widget

| Syarat | Bukti |
|---|---|
| MaterialApp, Scaffold, AppBar | `lib/main.dart` (`SmartFixApp`), semua screen |
| Single Child Layout: Container, SizedBox, Center/Align | `lib/widgets/part_card.dart`, `lib/screens/part_detail_screen.dart` (Stack + Align), `lib/screens/login_screen.dart` (Center) |
| Multi Child Layout: Column, Row, Stack | `lib/screens/part_detail_screen.dart` (Stack), `lib/screens/map_screen.dart` (Stack), semua form (Column/Row) |
| Basic widgets: Text, Button, Icon, Image, TextField | Semua screen; `Image.asset('assets/images/smartfix_logo.png')` di Login & Detail |
| Scrollable: ListView, GridView, SingleChildScrollView | ListView: Dasbor & Perbaikan; GridView: statistik Dasbor & ToolsScreen; SingleChildScrollView: Detail, Tambah Part, Profil, Kurs, Zona Waktu |

## State & Data

| Syarat | Bukti |
|---|---|
| Stateless widget | `SmartFixApp`, `ToolsScreen`, `DiagnosisScreen`, `PartCard`, `StatCard` |
| Stateful widget | `LoginScreen`, `DashboardScreen`, `RepairScreen`, `CurrencyScreen`, `MapScreen`, `ProfileScreen` |
| Model & object | `Part` / `WorkOrder` dibuat sebagai object dan di-passing antar layar (Detail menerima `Part`) |

## Navigation

| Syarat | Bukti |
|---|---|
| `Navigator.push()` | Dasbor → Detail Part; Tools → Kurs/Peta/Zona Waktu/Diagnosa |
| `Navigator.pop()` | Tambah Part / Detail setelah simpan/hapus (`pop(true)`) |
| `Navigator.pushReplacement()` | Login → MainLayout |
| `Navigator.pushAndRemoveUntil()` | Logout di Profil (dan 401 di teori — tidak ada di versi ini karena tanpa backend) |
| Passing Data | `PartDetailScreen(part: part)`, `AddWorkOrderScreen(parts: _parts)` |
| Bottom navigation bar | `lib/main_layout.dart` — 4 tab (Dasbor, Perbaikan, Alat, Profil) |

## HTTP Request

| Syarat | Bukti |
|---|---|
| Data dinamis & API | Kurs dari `https://open.er-api.com/v6/latest/USD` (tanpa API key) |
| Struktur JSON | `CurrencyRates.fromJson` — `lib/services/currency_service.dart` |
| Future, async, await | `CurrencyService.ambilKurs()`, `_muatKurs()` di CurrencyScreen |
| HTTP package | `http: ^1.6.0` di `pubspec.yaml` |

## Local Storage

| Syarat | Bukti |
|---|---|
| SharedPreferences | `lib/services/session_service.dart` — sesi login, nama pengguna, toggle notifikasi |
| Hive | `lib/services/hive_service.dart` — box `parts` & `work_orders`, adapter manual `PartAdapter` / `WorkOrderAdapter` / `WorkOrderItemAdapter` (tanpa build_runner), seed data demo |

## Notification & LBS

| Syarat | Bukti |
|---|---|
| Local Notification | `lib/services/notification_service.dart` — stok menipis, tiket selesai, dan pengingat terjadwal sekitar 1 jam setelah tiket baru dibuat selama statusnya masih Menunggu (`flutter_local_notifications`) |
| Push Notification | `lib/services/push_notification_service.dart` — Firebase Cloud Messaging, token tampil di Profil. **Syarat konfigurasi:** ganti `android/app/google-services.json` (placeholder) dengan file asli Firebase — lihat README.md |
| LBS | `lib/services/location_service.dart` + `lib/screens/map_screen.dart` — `geolocator` (posisi + jarak) dan `flutter_map` (OpenStreetMap, 6 gudang DIY) |
