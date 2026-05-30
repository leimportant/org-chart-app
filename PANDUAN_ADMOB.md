# Panduan Pasang Google Ads (AdMob) di Org Chart App

## Konfirmasi: Aplikasi Ini 100% Offline

Aplikasi Org Chart Builder **tidak membutuhkan API atau internet** untuk fungsi utamanya:
- Semua data struktur organisasi disimpan di memori lokal
- Drag & drop berjalan offline
- Export image/PDF menggunakan library lokal
- Tidak ada backend/server yang dibutuhkan

**Satu-satunya yang butuh internet adalah Google Ads (AdMob)** untuk menampilkan iklan.

---

## Step-by-Step Pasang Google AdMob

### Step 1: Daftar Akun AdMob

1. Buka [https://admob.google.com](https://admob.google.com)
2. Login dengan akun Google
3. Klik **"Get Started"** dan isi informasi yang diminta
4. Tunggu approval (biasanya 1-2 hari)

### Step 2: Buat App di AdMob Dashboard

1. Di sidebar, klik **Apps → Add App**
2. Pilih platform: **Android** dan/atau **iOS**
3. Jika belum publish, pilih **"No, I haven't published my app"**
4. Isi nama app: `Org Chart Builder`
5. Catat **App ID** yang diberikan (format: `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`)

### Step 3: Buat Ad Unit

1. Di app yang baru dibuat, klik **Ad Units → Add Ad Unit**
2. Pilih tipe iklan:
   - **Banner** — iklan strip di bawah layar (recommended)
   - **Interstitial** — iklan fullscreen (saat export selesai)
   - **Rewarded** — iklan video untuk unlock fitur
3. Beri nama ad unit dan klik **Create**
4. Catat **Ad Unit ID** (format: `ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY`)

### Step 4: Tambah Dependency Flutter

Edit `pubspec.yaml`:

```yaml
dependencies:
  google_mobile_ads: ^5.3.0
```

Lalu jalankan:

```bash
flutter pub get
```

### Step 5: Konfigurasi Android

Edit file `android/app/src/main/AndroidManifest.xml`, tambahkan di dalam tag `<application>`:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY"/>
```

> Ganti dengan App ID dari Step 2.

Pastikan `minSdkVersion` minimal 21 di `android/app/build.gradle`:

```gradle
defaultConfig {
    minSdkVersion 21
}
```

### Step 6: Konfigurasi iOS

Edit file `ios/Runner/Info.plist`, tambahkan:

```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY</string>
<key>SKAdNetworkItems</key>
<array>
  <dict>
    <key>SKAdNetworkIdentifier</key>
    <string>cstr6suwn9.skadnetwork</string>
  </dict>
</array>
```

### Step 7: Inisialisasi AdMob di App

Edit `lib/main.dart`, tambahkan inisialisasi:

```dart
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const OrgChartApp());
}
```

### Step 8: Buat Ad Helper

Buat file `lib/services/ad_helper.dart`:

```dart
import 'dart:io';

class AdHelper {
  // Gunakan test ID saat development, ganti dengan real ID saat production
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111'; // Test ID Android
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716'; // Test ID iOS
    }
    throw UnsupportedError('Platform tidak didukung');
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712'; // Test ID Android
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910'; // Test ID iOS
    }
    throw UnsupportedError('Platform tidak didukung');
  }
}
```

> ⚠️ **PENTING**: ID di atas adalah **Test ID** dari Google. Ganti dengan Ad Unit ID asli dari Step 3 saat production.

### Step 9: Tampilkan Banner Ad

Tambahkan banner di bagian bawah layar. Edit `lib/main.dart`:

```dart
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'services/ad_helper.dart';

class _OrgChartScreenState extends State<OrgChartScreen> {
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    // ... kode existing
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() {}),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAd = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ... kode existing
      bottomNavigationBar: _bannerAd != null
          ? SizedBox(
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : null,
    );
  }
}
```

### Step 10: Tampilkan Interstitial Ad (Opsional)

Tampilkan iklan fullscreen setelah user export chart:

```dart
InterstitialAd? _interstitialAd;

void _loadInterstitialAd() {
  InterstitialAd.load(
    adUnitId: AdHelper.interstitialAdUnitId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) => _interstitialAd = ad,
      onAdFailedToLoad: (error) => _interstitialAd = null,
    ),
  );
}

// Panggil setelah export selesai
void _showInterstitialAd() {
  if (_interstitialAd != null) {
    _interstitialAd!.show();
    _interstitialAd = null;
    _loadInterstitialAd(); // Load ulang untuk next time
  }
}
```

---

## Testing

Saat development, **selalu gunakan Test Ad Unit ID** yang sudah disediakan di Step 8. Jangan pernah klik iklan sendiri di production — ini melanggar kebijakan AdMob.

Untuk test di emulator:

```bash
flutter run
```

Iklan test akan muncul dengan label "Test Ad".

---

## Checklist Sebelum Publish

- [ ] Ganti semua Test Ad Unit ID dengan ID production
- [ ] Pastikan `AdHelper` menggunakan ID yang benar
- [ ] Test di real device (bukan emulator)
- [ ] Pastikan app sudah terdaftar di AdMob dashboard
- [ ] Review kebijakan AdMob (jangan taruh iklan yang menutupi konten)
- [ ] Tambahkan privacy policy di app (wajib untuk AdMob)

---

## Catatan

- Banner ad membutuhkan internet untuk load, tapi **app tetap berfungsi normal tanpa internet** — iklan hanya tidak muncul
- Jangan taruh terlalu banyak iklan agar tidak ditolak saat review
- Pendapatan baru bisa dicairkan setelah mencapai threshold $100
