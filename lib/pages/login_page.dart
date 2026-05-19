// ============================================================
// FILE: lib/pages/login_page.dart
// FUNGSI: Halaman login dengan username & password
//         Menyimpan status login ke SharedPreferences
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'main_page.dart'; // Halaman tujuan setelah login berhasil

// StatefulWidget = widget yang BISA berubah state-nya
// Digunakan karena ada interaksi user (mengetik, tombol)
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

// State class terpisah dari Widget class
// Semua logika dan variabel yang berubah ada di sini
class _LoginPageState extends State<LoginPage> {
  // TextEditingController = mengontrol dan membaca isi TextField
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // _formKey digunakan untuk validasi form
  final _formKey = GlobalKey<FormState>();

  // State variable: apakah sedang loading?
  bool _isLoading = false;

  // State variable: apakah password disembunyikan?
  bool _obscurePassword = true;

  // ============================================================
  // Fungsi login - dipanggil saat tombol Login ditekan
  // ============================================================
  Future<void> _login() async {
    // Validasi form terlebih dahulu
    // formKey.currentState!.validate() akan memanggil semua validator
    if (!_formKey.currentState!.validate()) return;

    // Set loading = true → tampilkan indikator loading
    setState(() => _isLoading = true);

    // Ambil nilai dari TextField
    final username =
        _usernameController.text.trim(); // trim() = hapus spasi di awal/akhir
    final password = _passwordController.text;

    // Simulasi delay login (karena tidak ada server autentikasi)
    // Di aplikasi nyata, ini adalah tempat untuk call API login
    await Future.delayed(const Duration(seconds: 1));

    // Validasi sederhana: username dan password tidak boleh kosong
    // (sudah dihandle validator, tapi double check di sini)
    if (username.isEmpty || password.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    // Simpan status login ke SharedPreferences
    // SharedPreferences = penyimpanan key-value persisten di device
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true); // Tandai sudah login
    await prefs.setString(
        'username', username); // Simpan username untuk ditampilkan di profil

    // Setelah login berhasil, pindah ke MainPage
    // pushAndRemoveUntil = pindah halaman DAN hapus semua halaman sebelumnya dari stack
    // Ini memastikan user tidak bisa kembali ke LoginPage dengan tombol Back
    if (mounted) {
      // mounted = widget masih ada di tree (belum di-dispose)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainPage()),
        (route) => false, // false = hapus semua route sebelumnya
      );
    }
  }

  // dispose() dipanggil saat widget dihancurkan
  // PENTING: selalu dispose controller untuk menghindari memory leak
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Scaffold = struktur dasar halaman Flutter
      backgroundColor: const Color(0xFF141414),

      body: SafeArea(
        // SafeArea = menghindari area notch/status bar/navigation bar
        child: SingleChildScrollView(
          // SingleChildScrollView = membuat konten bisa di-scroll
          // Berguna agar form tidak terpotong saat keyboard muncul
          padding: const EdgeInsets.all(32),
          child: Form(
            // Form widget untuk grup TextField yang bisa divalidasi bersama
            key: _formKey,
            child: Column(
              // Column = menyusun widget secara vertikal
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              // crossAxisAlignment.stretch = semua child mengisi lebar penuh
              children: [
                const SizedBox(height: 60), // Spacer vertikal

                // ── Logo & Judul ──────────────────────────────
                const Icon(
                  Icons.movie_filter,
                  color: Color(0xFFE50914), // Merah Netflix
                  size: 80,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Hydra Games',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masuk untuk melanjutkan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 50),

                // ── Input Username ────────────────────────────
                TextFormField(
                  controller: _usernameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Username',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: Icon(Icons.person, color: Colors.grey[500]),
                    filled: true,
                    fillColor: const Color(0xFF333333),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none, // Hilangkan border default
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE50914)),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.orange),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.orange),
                    ),
                  ),
                  // validator = fungsi validasi, dipanggil saat form.validate()
                  // Mengembalikan String (pesan error) jika invalid, null jika valid
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username tidak boleh kosong';
                    }
                    return null; // null = valid
                  },
                ),
                const SizedBox(height: 16),

                // ── Input Password ────────────────────────────
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword, // Sembunyikan teks jika true
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Password',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: Icon(Icons.lock, color: Colors.grey[500]),
                    // Tombol untuk show/hide password
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey[500],
                      ),
                      onPressed: () {
                        // setState() = memberitahu Flutter untuk rebuild widget
                        // HARUS dipanggil setiap kali mengubah state variable
                        setState(() {
                          _obscurePassword = !_obscurePassword; // Toggle
                        });
                      },
                    ),
                    filled: true,
                    fillColor: const Color(0xFF333333),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE50914)),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.orange),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.orange),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    if (value.length < 4) {
                      return 'Password minimal 4 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // ── Tombol Login ──────────────────────────────
                SizedBox(
                  height: 50, // Tinggi tombol
                  child: ElevatedButton(
                    // Jika _isLoading = true, onPressed = null (tombol disabled)
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        // Ternary operator: jika loading → tampilkan spinner
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        // Jika tidak loading → tampilkan teks
                        : const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // Hint untuk testing
                Text(
                  'Masukkan username & password apapun\n(minimal 4 karakter)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
