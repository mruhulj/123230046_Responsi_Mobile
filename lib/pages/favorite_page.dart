// ============================================================
// FILE: lib/pages/favorite_page.dart
// FUNGSI: Menampilkan daftar TV show yang difavoritkan
//         Data diambil dari Hive (database lokal)
//         Bisa dihapus, bisa klik ke detail
// ============================================================

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/favorite_show.dart'; // Model favorit
import 'detail_page.dart'; // Halaman detail

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil box favorit dari Hive
    final favoritesBox = Hive.box<FavoriteShow>('favorites');

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        title: const Text('Daftar Favorit'),
        automaticallyImplyLeading:
            false, // Hilangkan tombol back (karena ini tab)
      ),

      // ValueListenableBuilder = widget yang otomatis rebuild
      // setiap kali data di box berubah (add/delete)
      // Ini REACTIVE programming: UI otomatis update saat data berubah
      body: ValueListenableBuilder(
        valueListenable: favoritesBox.listenable(),
        // listenable() = mengubah box menjadi objek yang bisa didengarkan perubahannya

        builder: (context, Box<FavoriteShow> box, _) {
          // builder dipanggil ulang setiap kali box berubah
          // box.values = semua nilai yang tersimpan di box
          final favorites = box.values.toList();

          // Jika tidak ada favorit → tampilkan empty state
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    color: Colors.grey[700],
                    size: 80,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada favorit',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan game ke favorit\ndari halaman detail',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          // Ada favorit → tampilkan dalam ListView
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),

            // itemCount = jumlah item di list
            itemCount: favorites.length,

            // itemBuilder dipanggil untuk setiap item
            // index = posisi item (0, 1, 2, ...)
            itemBuilder: (context, index) {
              final show = favorites[index];
              return _FavoriteItem(show: show);
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// Widget _FavoriteItem
// FUNGSI: Menampilkan satu item di daftar favorit
// ============================================================
class _FavoriteItem extends StatelessWidget {
  final FavoriteShow show;

  const _FavoriteItem({required this.show});

  @override
  Widget build(BuildContext context) {
    final favoritesBox = Hive.box<FavoriteShow>('favorites');

    return Dismissible(
      // Dismissible = bisa di-swipe untuk dihapus
      // key HARUS unik untuk setiap item
      key: Key(show.id.toString()),
      direction: DismissDirection.endToStart, // Swipe dari kanan ke kiri

      // Widget yang muncul saat di-swipe (background merah dengan ikon hapus)
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red[800],
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete, color: Colors.white, size: 28),
            SizedBox(height: 4),
            Text('Hapus', style: TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),

      // Konfirmasi sebelum hapus
      confirmDismiss: (direction) async {
        // showDialog menampilkan dialog konfirmasi
        // Mengembalikan true jika user klik "Hapus", false jika klik "Batal"
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF2A2A2A),
            title: const Text('Hapus Favorit',
                style: TextStyle(color: Colors.white)),
            content: Text(
              'Hapus "${show.name}" dari favorit?',
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(context, false), // Kembali dengan false
                child:
                    const Text('Batal', style: TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pop(context, true), // Kembali dengan true
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },

      // Dipanggil setelah swipe dikonfirmasi
      onDismissed: (direction) async {
        // delete(key) = hapus data dengan key ID show
        await favoritesBox.delete(show.id);

        // Tampilkan snackbar
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('"${show.name}" dihapus dari favorit'),
              backgroundColor: Colors.grey[800],
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },

      // Konten utama item
      child: InkWell(
        // InkWell = area yang bisa diklik dengan efek ripple
        onTap: () {
          // Navigasi ke detail page
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailPage(showId: show.id),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1F1F1F),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // ── Gambar Thumbnail ───────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: show.imageUrl != null
                    ? Image.network(
                        show.imageUrl!,
                        width: 60,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 60,
                          height: 80,
                          color: const Color(0xFF2A2A2A),
                          child: const Icon(Icons.movie, color: Colors.grey),
                        ),
                      )
                    : Container(
                        width: 60,
                        height: 80,
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(Icons.movie, color: Colors.grey),
                      ),
              ),
              const SizedBox(width: 12),

              // ── Info Show ──────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul
                    Text(
                      show.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Rating
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          show.rating != null
                              ? show.rating!.toStringAsFixed(1)
                              : 'N/A',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Tombol Hapus ───────────────────────────────
              IconButton(
                icon:
                    const Icon(Icons.delete_outline, color: Color(0xFFE50914)),
                onPressed: () async {
                  // Konfirmasi hapus lewat dialog
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: const Color(0xFF2A2A2A),
                      title: const Text('Hapus Favorit',
                          style: TextStyle(color: Colors.white)),
                      content: Text(
                        'Hapus "${show.name}" dari favorit?',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Batal',
                              style: TextStyle(color: Colors.grey)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Hapus',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    await favoritesBox.delete(show.id);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
