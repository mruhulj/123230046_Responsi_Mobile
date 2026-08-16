# Flutter Responsi Mobile — TV Show Browser

Aplikasi Flutter untuk menjelajahi daftar acara/game (menggunakan API FreeToGame) dengan fitur login, halaman utama, detail item, dan daftar favorit. Dikerjakan untuk ujian responsi Praktikum Teknologi dan Pemrograman Mobile.

**Mahasiswa:** Muhammad Ruhul Jadid — 123230046

> Catatan: implementasi pada repo ini menggunakan basis kode yang sama dengan [`latres_mobile_123230046`](https://github.com/mruhulj/latres_mobile_123230046) (latihan responsi sebelumnya) — dikembangkan lebih lanjut untuk ujian responsi.

## Fitur

- Login page
- Home page — daftar item dari API
- Detail page — detail per item
- Favorite page — daftar item favorit
- Service layer terpisah (`TvService`) untuk komunikasi API — menerapkan pola Repository

## Struktur

```
lib/
├── models/favorite_show.dart
├── pages/login_page.dart
├── pages/home_page.dart
├── pages/main_page.dart
├── pages/detail_page.dart
├── pages/favorite_page.dart
├── services/tv_service.dart   # Service layer untuk fetch data API
└── main.dart
```

## Tech Stack

Flutter · Dart · REST API (FreeToGame)

## Menjalankan Project

```bash
flutter pub get
flutter run
```
