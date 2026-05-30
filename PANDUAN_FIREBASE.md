# Panduan Setup Firebase

## Step 1: Buat Firebase Project

1. Buka [console.firebase.google.com](https://console.firebase.google.com)
2. Klik **Add Project**
3. Nama: `Org Chart Builder`
4. Enable Google Analytics → pilih/buat Analytics account
5. Klik **Create Project**

## Step 2: Install Firebase CLI & FlutterFire

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure (jalankan di root project)
cd org_chart_app
flutterfire configure --project=your-project-id
```

Ini akan otomatis:
- Buat `lib/firebase_options.dart`
- Update `android/app/build.gradle`
- Update `ios/Runner/Info.plist`

## Step 3: Update main.dart

Setelah `flutterfire configure`, update init Firebase:

```dart
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

## Step 4: Enable Google Sign-In di Firebase Console

1. Firebase Console → **Authentication** → **Sign-in method**
2. Enable **Google** provider
3. Isi support email
4. Save

## Step 5: Setup Android

### SHA-1 Key (wajib untuk Google Sign-In)

```bash
# Debug key
cd android
./gradlew signingReport
```

Copy SHA-1, lalu:
1. Firebase Console → Project Settings → Your Apps → Android
2. Tambah SHA-1 fingerprint
3. Download ulang `google-services.json`
4. Taruh di `android/app/google-services.json`

## Step 6: Setup iOS (jika perlu)

1. Firebase Console → Add App → iOS
2. Bundle ID: `com.dinosaurus.orgChartApp`
3. Download `GoogleService-Info.plist`
4. Taruh di `ios/Runner/GoogleService-Info.plist`

## Step 7: Setup Web (jika perlu)

1. Firebase Console → Add App → Web
2. `flutterfire configure` sudah handle ini otomatis

---

## Melihat Data User

### Firebase Console Dashboard:

| Menu | Data |
|------|------|
| **Authentication → Users** | List semua user yang register/login |
| **Analytics → Dashboard** | DAU, MAU, retention |
| **Analytics → Events** | Custom events (login, export, create_chart) |
| **Analytics → Realtime** | User aktif sekarang |

### Tracking Events (sudah diimplementasi):

```dart
// Login event (otomatis saat sign in)
AuthService.logEvent('login', {'method': 'google'});

// Custom events (tambahkan di tempat yang relevan)
AuthService.logEvent('create_chart', {'layout': 'standard'});
AuthService.logEvent('export', {'type': 'pdf'});
AuthService.logEvent('cv_analyze');
```

---

## Troubleshooting

| Error | Solusi |
|-------|--------|
| `No Firebase App` | Pastikan `flutterfire configure` sudah dijalankan |
| `Sign in failed` | Cek SHA-1 sudah ditambah di Firebase Console |
| `PlatformException` | Pastikan `google-services.json` ada di `android/app/` |

---

## Biaya

| Service | Free Tier |
|---------|-----------|
| Authentication | 50K MAU gratis |
| Analytics | Unlimited, gratis |
| Firestore (jika nanti perlu) | 1GB storage, 50K reads/day |

Untuk app dengan < 50K user/bulan, **sepenuhnya gratis**.
