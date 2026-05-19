// ============================================================
// FILE: lib/pages/detail_page.dart
// FUNGSI: Menampilkan detail lengkap satu TV show
//         Termasuk tombol favorit untuk add/remove dari favorit
// ============================================================

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../services/tv_service.dart'; // Service API
import '../models/favorite_show.dart'; // Model favorit

class DetailPage extends StatefulWidget {
  final int showId; // ID show yang akan ditampilkan

  const DetailPage({super.key, required this.showId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  // Data detail show dari API
  Map<String, dynamic>? _showData;

  bool _isLoading = true;
  String? _errorMessage;

  // Apakah show ini sudah ada di favorit?
  bool _isFavorite = false;

  // Referensi ke box Hive yang sudah dibuka di main.dart
  late Box<FavoriteShow> _favoritesBox;

  @override
  void initState() {
    super.initState();

    // Ambil box favorit (sudah dibuka di main.dart)
    _favoritesBox = Hive.box<FavoriteShow>('favorites');

    _loadDetail();
  }

  // ============================================================
  // Ambil detail show dari API
  // ============================================================
  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // widget.showId = akses property dari StatefulWidget
      // Dalam State, kita akses data widget dengan "widget.namaProperty"
      final data = await TvService.fetchShowDetail(widget.showId);

      setState(() {
        _showData = data;
        _isLoading = false;

        // Cek apakah show ini sudah ada di favorit
        // _favoritesBox.containsKey(key) = cek apakah key ada di box
        // Kita pakai ID show sebagai key
        _isFavorite = _favoritesBox.containsKey(widget.showId);
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat detail: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // Toggle favorit: add jika belum ada, remove jika sudah ada
  // ============================================================
  Future<void> _toggleFavorite() async {
    if (_showData == null) return;

    if (_isFavorite) {
      // Hapus dari favorit
      // delete(key) = hapus data dengan key tersebut dari Hive
      await _favoritesBox.delete(widget.showId);

      // Tampilkan snackbar konfirmasi
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dihapus dari favorit'),
            backgroundColor: Colors.grey,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else {
      // Tambah ke favorit
      // Buat objek FavoriteShow dari data API
      final favoriteShow = FavoriteShow(
        id: widget.showId,
        name: _showData!['name'] as String? ?? 'Unknown',
        imageUrl: TvService.extractImageUrl(_showData!),
        rating: TvService.extractRating(_showData!),
      );

      // put(key, value) = simpan data ke Hive dengan key tertentu
      // Kita pakai ID show sebagai key agar mudah dicari dan dihapus nanti
      await _favoritesBox.put(widget.showId, favoriteShow);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ditambahkan ke favorit ❤️'),
            backgroundColor: Color(0xFFE50914),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }

    // Update state
    setState(() {
      _isFavorite = !_isFavorite; // Toggle nilai boolean
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),

      // AppBar sederhana dengan tombol kembali
      appBar: AppBar(
        title: Text(_showData?['name'] ?? 'Detail'),
        // Tombol back otomatis ditambahkan oleh AppBar
        // karena halaman ini di-push ke navigation stack
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () =>
              Navigator.pop(context), // Kembali ke halaman sebelumnya
        ),
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Loading state
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE50914)),
      );
    }

    // Error state
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(_errorMessage!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: _loadDetail, child: const Text('Coba Lagi')),
          ],
        ),
      );
    }

    // Data state
    if (_showData == null) return const SizedBox();

    final show =
        _showData!; // ! = null assertion (kita yakin tidak null di sini)

    // Ekstrak semua data yang diperlukan
    final name = show['name'] as String? ?? 'Unknown';
    final imageUrl = TvService.extractImageUrl(show);
    final rating = TvService.extractRating(show);
    final genres = TvService.extractGenres(show);
    final summary =
        TvService.cleanSummary(show['short_description'] as String?);
    final network = show['network']?['name'] as String?;
    final status = show['status'] as String?;
    final premiered = show['premiered'] as String?;
    final language = show['language'] as String?;

    // SingleChildScrollView karena konten bisa panjang
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Gambar Banner ─────────────────────────────────
          Stack(
            // Stack = menumpuk widget di atas satu sama lain
            children: [
              // Gambar utama
              imageUrl != null
                  ? Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 350,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 350,
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(Icons.movie,
                            color: Colors.grey, size: 80),
                      ),
                    )
                  : Container(
                      height: 350,
                      color: const Color(0xFF2A2A2A),
                      child:
                          const Icon(Icons.movie, color: Colors.grey, size: 80),
                    ),

              // Gradient overlay di bawah gambar agar teks terbaca
              Positioned(
                // Positioned = posisikan widget di dalam Stack
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF141414).withOpacity(0.9),
                        const Color(0xFF141414),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Konten Info ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Rating & Info dasar
                Row(
                  children: [
                    // Rating
                    if (rating != null) ...[
                      // ...[list] = spread operator, menambahkan elemen list ke dalam list induk
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    // Status
                    if (status != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: status == 'Running'
                              ? Colors.green.withOpacity(0.2)
                              : Colors.grey.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: status == 'Running'
                                ? Colors.green
                                : Colors.grey,
                          ),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: status == 'Running'
                                ? Colors.green
                                : Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Genre
                if (genres.isNotEmpty) ...[
                  Wrap(
                    // Wrap = seperti Row tapi otomatis pindah baris jika tidak muat
                    spacing: 8, // Jarak horizontal antar chip
                    children: genres.map((genre) {
                      // map() = transformasi setiap elemen list
                      return Chip(
                        label: Text(
                          genre,
                          style: const TextStyle(
                            color: Color(0xFFE50914),
                            fontSize: 11,
                          ),
                        ),
                        backgroundColor:
                            const Color(0xFFE50914).withOpacity(0.1),
                        side: const BorderSide(
                            color: Color(0xFFE50914), width: 0.5),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      );
                    }).toList(), // toList() karena Wrap membutuhkan List, bukan Iterable
                  ),
                  const SizedBox(height: 12),
                ],

                // Info tambahan (Network, Premiered, Language)
                _buildInfoRow(Icons.tv, 'Release Date', network ?? 'Unknown'),
                if (premiered != null)
                  _buildInfoRow(
                      Icons.calendar_today, 'Tayang Perdana', premiered),
                if (language != null)
                  _buildInfoRow(Icons.language, 'Bahasa', language),

                const SizedBox(height: 16),

                // ── Tombol Aksi ───────────────────────────────
                Row(
                  children: [
                    // Tombol "Nonton" (placeholder, karena kita tidak punya link video)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Game belum tersedia 😅'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.gamepad),
                        label: const Text('Mainkan'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Tombol Favorit
                    SizedBox(
                      height: 46,
                      width: 46,
                      child: OutlinedButton(
                        onPressed: _toggleFavorite,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: BorderSide(
                            color: _isFavorite
                                ? const Color(0xFFE50914)
                                : Colors.grey,
                          ),
                          backgroundColor: _isFavorite
                              ? const Color(0xFFE50914).withOpacity(0.1)
                              : Colors.transparent,
                        ),
                        child: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite
                              ? const Color(0xFFE50914)
                              : Colors.grey,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(color: Color(0xFF333333)),
                const SizedBox(height: 12),

                // ── Overview/Summary ──────────────────────────
                const Text(
                  'Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 14,
                    height: 1.6, // Line height untuk keterbacaan
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget untuk menampilkan satu baris info
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          Flexible(
            // Flexible = mengambil ruang yang tersisa, membungkus teks jika terlalu panjang
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
