// ============================================================
// FILE: lib/pages/main_page.dart
// FUNGSI: Halaman pembungkus yang berisi BottomNavigationBar
//         untuk navigasi antara Home, Favorit, dan Profil
// ============================================================

import 'package:flutter/material.dart';

import 'home_page.dart';      // Tab 0: Daftar shows
import 'favorite_page.dart';  // Tab 1: Daftar favorit
import 'profile_page.dart';   // Tab 2: Profil user

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

  // _currentIndex = tab yang sedang aktif (0=Home, 1=Favorit, 2=Profil)
  int _currentIndex = 0;

  // Daftar halaman yang ditampilkan sesuai tab aktif
  // Menggunakan const agar tidak di-rebuild setiap kali ganti tab
  final List<Widget> _pages = const [
    HomePage(),
    FavoritePage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // body menampilkan halaman sesuai index yang dipilih
      // IndexedStack = menampilkan satu child sesuai index
      // Keuntungan vs langsung _pages[_currentIndex]:
      // IndexedStack TIDAK rebuild semua page, hanya show/hide
      // Sehingga scroll position dan state halaman tetap tersimpan
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // BottomNavigationBar = navigasi bawah
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex, // Tab yang aktif
        onTap: (index) {
          // Dipanggil saat user mengetuk tab
          setState(() {
            _currentIndex = index; // Ganti tab aktif
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),  // Icon berbeda saat aktif
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
