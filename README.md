# MoneyNote 💰

Aplikasi pencatatan pemasukan dan pengeluaran sederhana (Money Tracker) yang dibangun menggunakan Flutter. Project ini didesain sebagai *production-grade* template dengan menerapkan *Clean Architecture* dan berbagai *best practices* terbaru.

## 🌟 Fitur Utama
- **Dashboard Interaktif**: Ringkasan saldo, total pemasukan, dan total pengeluaran bulan ini.
- **Pencatatan Transaksi**: Tambah transaksi pemasukan & pengeluaran dengan kategori yang dapat disesuaikan.
- **Daftar Transaksi**: Lihat daftar transaksi terbaru, ubah, atau hapus dengan mudah (swipe to delete).
- **Laporan Keuangan**: Pantau grafik/statistik ringkasan perbandingan uang masuk dan keluar.
- **Offline First**: Menggunakan `Hive` untuk penyimpanan lokal super cepat, aplikasi bisa digunakan tanpa internet.
- **Material 3 Design**: Antarmuka modern, *clean*, dan mendukung tema responsif.

## 🛠️ Tech Stack & Architecture
- **Framework**: Flutter (Dart)
- **Architecture**: Feature-First Clean Architecture
- **State Management**: Riverpod (v2.x with code generation)
- **Local Database**: Hive (NoSQL, Fast Key-Value DB)
- **Routing**: GoRouter (Declarative routing)
- **UI Toolkit**: Material 3, Google Fonts (Poppins)

## 📁 Struktur Folder
```
lib/
├── core/                  # Core config, theme, router, database services
├── features/              # Feature modules (Dashboard, Transaction, Wallet, Report)
├── shared/                # Shared widgets, models, dan repositories
└── main.dart              # Entry point aplikasi
```

## 🚀 Cara Menjalankan Project

1. **Pastikan Flutter SDK Terinstall**
   Cek versi Flutter Anda:
   ```bash
   flutter --version
   ```

2. **Clone & Install Dependencies**
   ```bash
   git clone <repo-url>
   cd money_note
   flutter pub get
   ```

3. **Generate Code (Wajib)**
   Project ini menggunakan Riverpod Generator. Jika Anda memodifikasi model atau provider, jalankan:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Jalankan Aplikasi**
   ```bash
   flutter run
   ```

## 🧪 Testing
Project ini dilengkapi dengan *Unit Test* dan *Widget Test*. Untuk menjalankan *test* beserta *coverage*-nya:
```bash
flutter test --coverage
```

## 📦 Build Release (APK)
Untuk membuat APK yang bisa diinstall di perangkat Android:
```bash
flutter build apk --release
```
File APK akan berada di `build/app/outputs/flutter-apk/app-release.apk`.

## 👨‍💻 Kontributor
- Senior Flutter Architect - Developed for Best Practices Demonstration.
