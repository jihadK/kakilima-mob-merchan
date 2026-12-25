# KAKI LIMA Pedagang — App Pedagang

App Flutter untuk pedagang kaki lima (keliling / mangkal): mulai jualan, terima pesanan, kelola dagangan. Dibuat sesimpel mungkin (PR-01..05): teks dasar 18, tombol besar >= 64dp, aksi harian 1 ketukan.

- Nama paket Android: `id.kakilima.merchant` · nama tampilan: **KAKI LIMA Pedagang**
- Flavor `dev`: `id.kakilima.merchant.dev` · **KAKI LIMA Pedagang (Dev)** — bisa terpasang berdampingan dengan prod.
- Repo: https://github.com/jihadK/kakilima-mob-merchan
- Status: **kerangka** (belum ada fitur; satu layar sambutan untuk membuktikan tema pedagang).
- Platform: Android dulu (iOS rilis 2).

## Prasyarat

- Flutter **3.50.x stable** (Dart 3.14), Android SDK 36, JDK 17. Template Android: Gradle 9.5, AGP 9.3.1, Kotlin 2.4.20, Kotlin DSL (`*.gradle.kts`).
- Paket bersama **`kakilima_core`** di-clone bersebelahan:

```
mobile/
  kakilima-mob-core/     # https://github.com/jihadK/kakilima-mob-core
  kakilima-mob-cust/
  kakilima-mob-merchan/  # repo ini
```

## Menjalankan

Flavor wajib disebut (`dev` atau `prod`):

```bash
flutter pub get
flutter run --flavor dev                                          # API http://10.0.2.2:8000/api/v1 (emulator)
flutter run --flavor dev --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1   # HP fisik ke laptop
flutter build apk --debug --flavor dev
flutter build apk --release --flavor prod --dart-define=API_BASE_URL=https://<domain>/api/v1
```

Atau dari file (salin dulu contoh; `dart_define/*.json` tidak di-commit):

```bash
cp dart_define/dev.example.json dart_define/dev.json
flutter run --flavor dev --dart-define-from-file=dart_define/dev.json
```

| Pengaturan | Nilai |
|---|---|
| `--flavor` | `dev` (id `.dev`, label "(Dev)") / `prod` |
| `--dart-define=API_BASE_URL` | URL API lengkap dengan `/api/v1`. Prod wajib `https`. Dev bawaan `http://10.0.2.2:8000/api/v1` |
| `--dart-define=APP_ENV` | Opsional; bila kosong ikut flavor |

Build debug mengizinkan `http://` (cleartext) hanya untuk server dev; rilis wajib `https`.
Header `X-App-Version` (dari `version` pubspec) dan `X-Timezone` (zona HP) diisi otomatis lewat `loadKlClientInfo()` di `main()`.

## Struktur

```
lib/
  main.dart                 # loadKlClientInfo() + ProviderScope
  app/app.dart              # MaterialApp.router, tema KlTheme.merchant(), l10n
  app/router.dart           # go_router (routerProvider)
  features/<fitur>/{data,domain,presentation}/
  features/welcome/presentation/welcome_screen.dart
  l10n/app_id.arb           # teks Bahasa Indonesia; l10n/gen/ hasil `flutter gen-l10n`
dart_define/*.example.json  # contoh konfigurasi
```

Material diimpor dari `package:material_ui/material_ui.dart`. Tema (termasuk font Plus Jakarta Sans yang dibundel), klien dio, token, error, dan widget dasar berasal dari `kakilima_core`. Cara pindah dari path ke git dependency: lihat README `kakilima-mob-core`.

## Izin lokasi — SENGAJA BELUM ADA

Kerangka ini **tidak** meminta izin lokasi apa pun. Yang menyusul di **PLAN-02** (lokasi jualan):

- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION` (hanya bila benar-benar perlu).
- Foreground service tipe `location` (`FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_LOCATION`) dengan notifikasi permanen kanal `kl_sesi` selama mode Keliling.
- `POST_NOTIFICATIONS` (Android 13+), geofence untuk mode Mangkal (`lokasi.mangkal_radius_m`).
- Penanganan izin ditolak / GPS mati, kirim posisi hanya saat "sedang berjualan".

Jangan menambahkannya sebelum rencana PLAN-02 dan kebijakan privasi Play Store siap.

## Perintah

```bash
flutter analyze
flutter test
flutter build apk --debug --flavor dev
```

## Belum ada / menyusul

- `google-services.json` (FCM) — taruh di `android/app/` (atau `android/app/src/<flavor>/`), tidak di-commit.
- Signing rilis (`key.properties` + keystore, tidak di-commit). Sekarang rilis masih ditandatangani kunci debug.
- Ikon launcher masih sementara (gerobak putih di atas cokelat kecap, dibedakan dari app Pembeli yang oranye); ganti dengan aset final dari desain.
