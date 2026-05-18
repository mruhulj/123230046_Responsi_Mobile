// ============================================================
// FILE: lib/main.dart
// FUNGSI: Entry point utama aplikasi Flutter
// ============================================================

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/favorite_show.dart';   // Model data untuk favorit
import 'pages/login_page.dart';        // Halaman login
import 'pages/main_page.dart';         // Halaman utama (dengan BottomNav)

// Fungsi main() adalah titik awal program Flutter
void main() async {
  // Memastikan Flutter binding sudah siap sebelum kita
  // melakukan operasi async (seperti membuka Hive)
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Hive - database lokal untuk menyimpan favorit
  // hive_flutter menyederhanakan setup di Flutter
  await Hive.initFlutter();

  // Daftarkan adapter agar Hive tahu cara menyimpan objek FavoriteShow
  // typeId harus unik (kita set 0 di model)
  Hive.registerAdapter(FavoriteShowAdapter());

  // Buka "box" (semacam tabel/koleksi) bernama 'favorites'
  // Box ini akan menyimpan semua show yang difavoritkan
  await Hive.openBox<FavoriteShow>('favorites');

  // Cek apakah user sudah login sebelumnya
  // SharedPreferences menyimpan data sederhana (key-value) secara persisten
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  // Operator ?? artinya: jika null, gunakan nilai default (false)

  // Jalankan aplikasi Flutter
  runApp(MyApp(isLoggedIn: isLoggedIn));
}

// MyApp adalah root widget dari seluruh aplikasi
// StatelessWidget = widget yang tidak berubah state-nya
class MyApp extends StatelessWidget {
  final bool isLoggedIn; // Apakah user sudah login?

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NontonSkuy',
      debugShowCheckedModeBanner: false, // Hilangkan banner "DEBUG" di pojok kanan atas

      // Tema aplikasi - dark theme seperti Netflix
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF141414), // Background hitam
        primaryColor: const Color(0xFFE50914),            // Merah Netflix
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE50914),
          secondary: Color(0xFFE50914),
          surface: Color(0xFF1F1F1F),
        ),
        // Tema untuk AppBar
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF141414),
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        // Tema untuk BottomNavigationBar
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1A1A1A),
          selectedItemColor: Color(0xFFE50914),
          unselectedItemColor: Colors.grey,
        ),
        // Tema untuk tombol
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE50914),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        fontFamily: 'Roboto',
      ),

      // Tentukan halaman awal berdasarkan status login
      // Jika sudah login → langsung ke MainPage
      // Jika belum login → ke LoginPage
      home: isLoggedIn ? const MainPage() : const LoginPage(),
    );
  }
}
