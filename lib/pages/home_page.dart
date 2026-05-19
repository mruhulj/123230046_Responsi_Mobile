// ============================================================
// FILE: lib/pages/home_page.dart
// FUNGSI: Menampilkan daftar TV shows dari API TVMaze
//         dalam bentuk grid dengan gambar, judul, dan rating
// ============================================================

import 'package:flutter/material.dart';

import '../services/tv_service.dart'; // Service untuk fetch API (dipisah dari UI)
import 'detail_page.dart'; // Halaman detail show

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // shows = daftar shows yang sudah diambil dari API
  // List<Map<String, dynamic>> karena kita tidak wajib buat model dulu (sesuai soal)
  List<dynamic> showsList = [];

  // _isLoading = apakah sedang fetching data?
  bool _isLoading = true;

  // _errorMessage = pesan error jika fetch gagal
  String? _errorMessage;

  // initState() dipanggil SEKALI saat widget pertama kali dibuat
  // Tempat untuk inisialisasi: fetch data awal, dsb
  @override
  void initState() {
    super.initState();
    _loadShows(); // Langsung fetch data saat halaman dibuka
  }

  // ============================================================
  // Fungsi untuk mengambil data shows dari API
  // ============================================================
  Future<void> _loadShows() async {
    // Set state: mulai loading, hapus error sebelumnya
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Panggil service untuk fetch data
      // await = tunggu sampai selesai
      final shows = await TvService.fetchShows();

      // Berhasil → update state dengan data baru
      setState(() {
        showsList = shows;
        _isLoading = false;
      });
    } catch (e) {
      // Gagal → tampilkan pesan error
      setState(() {
        _errorMessage = 'Gagal memuat data: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),

      // CustomScrollView memungkinkan kombinasi SliverAppBar + Grid
      body: CustomScrollView(
        slivers: [
          // SliverAppBar = AppBar yang bisa collapse/expand saat scroll
          SliverAppBar(
            floating: true, // Muncul kembali saat scroll ke atas
            pinned: false,
            backgroundColor: const Color(0xFF141414),
            title: Row(
              children: [
                const Icon(
                  Icons.gamepad,
                  color: Color(0xFFE50914),
                  size: 28,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Browse Game',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            // Tombol refresh di kanan AppBar
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: _loadShows, // Panggil ulang _loadShows
                tooltip: 'Refresh',
              ),
            ],
          ),

          // Isi konten (loading / error / grid shows)
          _buildBody(),
        ],
      ),
    );
  }

  // ============================================================
  // Method untuk membangun konten utama berdasarkan state
  // Dipisah agar build() lebih bersih dan readable
  // ============================================================
  Widget _buildBody() {
    // Jika sedang loading → tampilkan spinner
    if (_isLoading) {
      return const SliverFillRemaining(
        // SliverFillRemaining = mengisi sisa ruang di CustomScrollView
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Color(0xFFE50914), // Spinner warna merah
              ),
              SizedBox(height: 16),
              Text(
                'Memuat shows...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Jika ada error → tampilkan pesan error + tombol retry
    if (_errorMessage != null) {
      return SliverFillRemaining(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loadShows,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Jika data berhasil dimuat → tampilkan grid
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverGrid(
        // SliverGrid = grid yang bekerja di dalam CustomScrollView

        // GridDelegate = aturan tata letak grid
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 kolom
          childAspectRatio:
              0.65, // Rasio lebar:tinggi setiap cell (0.65 = lebih tinggi dari lebar)
          crossAxisSpacing: 10, // Jarak horizontal antar item
          mainAxisSpacing: 10, // Jarak vertikal antar item
        ),

        delegate: SliverChildBuilderDelegate(
          // Builder dipanggil untuk setiap item di grid
          (context, index) {
            final show = showsList[index]; // Ambil data show berdasarkan index
            return _ShowCard(show: show); // Tampilkan card untuk setiap show
          },
          childCount: showsList.length, // Jumlah total item
        ),
      ),
    );
  }
}

// ============================================================
// Widget _ShowCard
// FUNGSI: Menampilkan satu show dalam bentuk kartu
//         Dipisah sebagai widget tersendiri agar kode lebih rapi
// ============================================================
class _ShowCard extends StatelessWidget {
  final Map<String, dynamic> show; // Data satu show

  const _ShowCard({required this.show});

  @override
  Widget build(BuildContext context) {
    // Ekstrak data yang diperlukan menggunakan helper dari TvService
    final imageData = TvService.extractImageUrl(show);
    final rating = TvService.extractRating(show);
    final title = show['title'] as String? ?? 'Untitled';
    final showId = show['id'] as int;
    final genre = show['genre'] as String? ?? 'Unknown';

    return GestureDetector(
      // GestureDetector = mendeteksi gesture user (tap, swipe, dll)
      onTap: () {
        // Navigasi ke DetailPage saat card ditekan
        // Navigator.push = menambah halaman baru ke navigation stack
        Navigator.push(
          context,
          MaterialPageRoute(
            // builder: fungsi yang membangun halaman tujuan
            builder: (_) => DetailPage(showId: showId),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(8),
          // Bayangan halus
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          // ClipRRect = memotong child dengan sudut rounded
          borderRadius: BorderRadius.circular(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Gambar Show ───────────────────────────────
              Expanded(
                // Expanded = mengisi ruang yang tersisa di dalam Column
                flex: 3, // Mengambil 3/4 dari total space
                child: imageData != null
                    ? Image.network(
                        imageData,
                        width: double.infinity, // Lebar penuh
                        fit: BoxFit
                            .cover, // Potong gambar agar mengisi container
                        // Tampilkan loading saat gambar sedang download
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null)
                            return child; // Sudah selesai
                          return Container(
                            color: const Color(0xFF2A2A2A),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFE50914),
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                        // Tampilkan placeholder jika gambar gagal dimuat
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFF2A2A2A),
                            child: const Icon(
                              Icons.broken_image,
                              color: Colors.grey,
                              size: 40,
                            ),
                          );
                        },
                      )
                    // Jika tidak ada URL gambar
                    : Container(
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(
                          Icons.movie,
                          color: Colors.grey,
                          size: 40,
                        ),
                      ),
              ),

              // ── Info Show (Judul & Rating) ─────────────────
              Expanded(
                flex: 1, // Mengambil 1/4 dari total space
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Judul
                      Text(
                        title,
                        maxLines: 2, // Maksimal 2 baris
                        overflow: TextOverflow
                            .ellipsis, // Potong dengan "..." jika terlalu panjang
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Rating
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            // Jika genre null → tampilkan "N/A"
                            // toStringAsFixed(1) = format angka dengan 1 desimal
                            genre,
                            style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
