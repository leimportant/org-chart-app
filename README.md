# Org Chart Builder

Aplikasi Flutter untuk membuat struktur organisasi dengan drag & drop, multiple layout, export PDF/Image, dan CV Analyzer — **100% offline**.

![Flutter](https://img.shields.io/badge/Flutter-3.41.9-blue) ![Dart](https://img.shields.io/badge/Dart-3.11.5-blue) ![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-green)

---

## Screenshots

| Onboarding | Home | Layout Picker |
|:---:|:---:|:---:|
| ![Onboarding](screenshots/onboarding.png) | ![Home](screenshots/home.png) | ![Layout](screenshots/layout_picker.png) |

| Editor | CV Analyzer | Export |
|:---:|:---:|:---:|
| ![Editor](screenshots/editor.png) | ![CV](screenshots/cv_analyzer.png) | ![Export](screenshots/export.png) |

> Tambahkan screenshots ke folder `screenshots/` setelah running app.

---

## Features

### Org Chart Builder
- **3 Layout Style** — Standard, With Job Description, With Photo/Avatar
- **Drag & Drop** — Seret node untuk pindahkan level/parent
- **Promote to Root** — Drag ke top untuk jadikan pimpinan baru
- **8 Color Schemes** — Blue, Purple, Teal, Orange, Rose, Slate, Emerald, Dark
- **4 Templates** — Startup, Corporate, School, Government
- **Undo/Redo** — Bisa undo semua perubahan
- **Search Member** — Cari nama, node di-highlight
- **Zoom & Pan** — InteractiveViewer dengan zoom indicator
- **Export Image/PDF** — Clean export tanpa icon buttons
- **Curved Bezier Lines** — Connector smooth antar node

### CV Analyzer
- **Upload PDF** — Extract teks otomatis dari file PDF
- **Paste Text** — Input manual teks CV
- **Rule-based Scoring** — Score 0-100 berdasarkan kelengkapan
- **Section Check** — Contact, Education, Experience, Skills, Summary
- **Tips Improvement** — Saran perbaikan spesifik

### General
- **Offline 100%** — Tidak butuh internet (kecuali ads)
- **Dark Mode** — Toggle light/dark
- **Multi Language** — Auto-detect ID/EN, bisa manual switch di Settings
- **Data Persistent** — Tersimpan lokal, tidak hilang saat restart
- **Google AdMob** — Banner + Interstitial ads
- **Modern Onboarding** — 4 slide gradient dengan org pattern background

---

## Tech Stack

| Package | Fungsi | License |
|---------|--------|---------|
| `google_mobile_ads` | AdMob ads | Apache 2.0 |
| `syncfusion_flutter_pdf` | PDF text extraction | [Community License](https://www.syncfusion.com/products/communitylicense) * |
| `pdf` + `printing` | Generate & print PDF | Apache 2.0 |
| `file_picker` | Pick file dari device | MIT |
| `shared_preferences` | Local storage | BSD-3 |
| `google_fonts` | Poppins font | Apache 2.0 |
| `uuid` | Generate unique ID | MIT |
| `path_provider` | File system paths | BSD-3 |

> \* **Syncfusion Community License**: Gratis untuk individu dan perusahaan dengan revenue < $1 juta/tahun. Daftar di [syncfusion.com/products/communitylicense](https://www.syncfusion.com/products/communitylicense).

---

## Policy Compliance

| Policy | Status | Catatan |
|--------|--------|---------|
| Google AdMob | ✅ OK | Wajib tambah Privacy Policy di app listing |
| Play Store | ✅ OK | Tidak ada pelanggaran content policy |
| Syncfusion License | ✅ OK | Gratis via Community License (revenue < $1M) |
| Data Privacy | ✅ OK | Semua data lokal, tidak ada data dikirim ke server |
| Offline Claim | ✅ OK | Semua fitur utama offline, ads butuh internet tapi app tetap jalan |

**Yang perlu disiapkan sebelum publish:**
1. Privacy Policy URL (wajib untuk AdMob)
2. Daftar Syncfusion Community License
3. Ganti test Ad Unit IDs dengan production IDs

---

## Getting Started

### Prerequisites

- Flutter SDK `>= 3.41.0`
- Dart SDK `>= 3.11.0`
- Android Studio / VS Code
- (Optional) Chrome untuk web testing

### Clone & Setup

```bash
# Clone repository
git clone https://github.com/your-username/org_chart_app.git
cd org_chart_app

# Install dependencies
flutter pub get

# Generate app icon (jika belum)
dart run tool/generate_icon.dart
dart run flutter_launcher_icons

# Run di Chrome (web)
flutter run -d chrome

# Run di Windows
flutter run -d windows

# Run di Android emulator
flutter run -d emulator-5554

# Build APK
flutter build apk --release

# Build Web
flutter build web
```

### Folder Structure

```
lib/
├── main.dart                          # Entry point, dark mode, routing
├── l10n/
│   └── app_strings.dart               # Localization (EN/ID)
├── models/
│   ├── org_node.dart                  # Node model (name, title, jobDesc, photo)
│   └── org_chart.dart                 # Chart model (name, layout, colorScheme)
├── pages/
│   ├── onboarding_page.dart           # 4-slide gradient onboarding
│   ├── home_page.dart                 # Home + bottom nav (Org/CV)
│   ├── theme_picker_page.dart         # Layout picker (3 styles)
│   ├── org_chart_editor.dart          # Main editor (drag/drop, undo, search)
│   ├── cv_analyzer_page.dart          # CV input + result
│   └── settings_page.dart             # Language + about
├── widgets/
│   └── org_chart_widget.dart          # Tree widget (bezier lines, 3 layouts)
├── themes/
│   ├── app_themes.dart                # Layout types (Standard, JobDesc, Photo)
│   └── color_schemes.dart             # 8 color schemes
├── services/
│   ├── ad_helper.dart                 # AdMob unit IDs
│   ├── export_service.dart            # Export image/PDF
│   └── cv_analyzer_service.dart       # Rule-based CV scoring
└── data/
    └── templates.dart                 # 4 org chart templates
```

---

## Tutorial Penggunaan

### 1. Buat Org Chart Baru

1. Buka app → tap icon **+** di kanan atas
2. Pilih layout style (Standard / With Job Desc / With Photo)
3. Isi nama chart dan nama pimpinan (root)
4. Tap **Create** → masuk editor

### 2. Edit Org Chart

- **Tambah anggota**: Tap icon ➕ pada node, atau FAB di kanan bawah
- **Edit nama/jabatan**: Tap icon ✏️ pada node
- **Hapus anggota**: Tap icon ✕ pada node
- **Pindah posisi**: Drag node ke node lain (jadi child-nya)
- **Jadikan pimpinan**: Drag node ke root → pilih "Jadikan pimpinan"
- **Undo/Redo**: Tap icon di AppBar
- **Cari anggota**: Tap icon 🔍
- **Ganti warna**: Tap icon 🎨

### 3. Export

1. Tap icon download di AppBar
2. Pilih **Export Image** atau **Export PDF**
3. Icon buttons otomatis hilang dari hasil export
4. Share atau save file

### 4. CV Analyzer

1. Tap tab **CV ANALYZER** di bottom nav
2. Upload file PDF atau paste teks CV
3. Tap **Analyze CV**
4. Lihat score, section checklist, dan tips perbaikan

### 5. Settings

- **Dark Mode**: Toggle icon 🌙/☀️ di AppBar home
- **Language**: Settings → pilih English / Bahasa Indonesia
- **Templates**: Tersedia di home page, tap untuk langsung pakai

---

## Build & Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (untuk Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release

# Windows
flutter build windows --release
```

---

## Konfigurasi AdMob (Production)

1. Edit `lib/services/ad_helper.dart` — ganti test IDs dengan production IDs
2. Edit `android/app/src/main/AndroidManifest.xml` — ganti App ID
3. Edit `ios/Runner/Info.plist` — tambah GADApplicationIdentifier

Lihat `PANDUAN_ADMOB.md` untuk panduan lengkap.

---

## License

MIT License — Free to use and modify.

**Note**: Syncfusion package memerlukan [Community License](https://www.syncfusion.com/products/communitylicense) (gratis untuk individu/small business).
