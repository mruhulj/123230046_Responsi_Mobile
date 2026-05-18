// ============================================================
// FILE: lib/pages/profile_page.dart
// FUNGSI: Menampilkan profil user dengan username dari SharedPreferences
//         Ada kesan & pesan, dan tombol logout yang functional
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_page.dart'; // Halaman tujuan setelah logout

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  // Username yang tersimpan di SharedPreferences
  String _username = 'Pengguna';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  // ============================================================
  // Ambil username dari SharedPreferences
  // ============================================================
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    // getString() mengambil nilai String, null jika tidak ada
    final username = prefs.getString('username');

    setState(() {
      _username = username ?? 'Pengguna'; // Jika null, gunakan default
    });
  }

  // ============================================================
  // Fungsi logout
  // ============================================================
  Future<void> _logout() async {
    // Tampilkan dialog konfirmasi logout
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Logout',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Yakin mau logout? Kamu harus login lagi setelahnya.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE50914),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return; // Batal jika tidak dikonfirmasi

    // Hapus data session dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn'); // Hapus status login
    await prefs.remove('username');   // Hapus username

    // Navigasi ke halaman login dan hapus semua halaman sebelumnya
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false, // Hapus SEMUA route dari stack
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        title: const Text('Profil'),
        automaticallyImplyLeading: false,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            const SizedBox(height: 20),

            // ── Avatar ───────────────────────────────────────
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2A2A2A),
                border: Border.all(
                  color: const Color(0xFFE50914),
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.grey,
                size: 60,
              ),
            ),
            const SizedBox(height: 16),

            // ── Username ──────────────────────────────────────
            Text(
              _username,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Member NontonSkuy',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 32),

            // ── Card Kesan & Pesan ─────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1F1F1F),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF333333)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header card
                  Row(
                    children: [
                      const Icon(Icons.chat_bubble_outline,
                          color: Color(0xFFE50914), size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Kesan & Pesan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF333333), height: 20),

                  // Kesan
                  _buildKesanPesanItem(
                    icon: Icons.sentiment_very_satisfied,
                    label: 'Kesan',
                    // ===================================================
                    // TODO: Ganti dengan kesan kamu yang sebenarnya!
                    // ===================================================
                    text:
                        'Praktikum Mobile sangat seru dan menantang! '
                        'Banyak hal baru yang dipelajari, terutama tentang '
                        'Flutter dan cara membangun aplikasi mobile modern. '
                        'Senang bisa belajar dari teman-teman yang supportif.',
                  ),
                  const SizedBox(height: 12),

                  // Pesan
                  _buildKesanPesanItem(
                    icon: Icons.mail_outline,
                    label: 'Pesan',
                    // ===================================================
                    // TODO: Ganti dengan pesan kamu yang sebenarnya!
                    // ===================================================
                    text:
                        'Semoga praktikum Mobile terus berkembang dan makin '
                        'keren ke depannya! Terima kasih untuk para asisten '
                        'yang sudah sabar membimbing kami. '
                        'Sukses selalu! 🚀',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Info Aplikasi ─────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1F1F1F),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF333333)),
              ),
              child: Column(
                children: [
                  _buildInfoItem(Icons.info_outline, 'Versi Aplikasi', '1.0.0'),
                  const Divider(color: Color(0xFF333333), height: 20),
                  _buildInfoItem(Icons.api, 'Data Source', 'TVMaze API'),
                  const Divider(color: Color(0xFF333333), height: 20),
                  _buildInfoItem(Icons.code, 'Dibuat dengan', 'Flutter & Dart'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── Tombol Logout ─────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Logout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Helper: satu item kesan/pesan
  Widget _buildKesanPesanItem({
    required IconData icon,
    required String label,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFE50914), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Helper: satu baris info
  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 18),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }
}
