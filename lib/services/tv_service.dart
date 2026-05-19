// ============================================================
// FILE: lib/services/tv_service.dart
// FUNGSI: Mengelola semua komunikasi dengan API TVMaze
//         DIPISAH dari UI sesuai kriteria soal
//         Ini adalah "Service Layer" / "Repository Pattern"
// ============================================================

import 'dart:convert'; // Untuk decode JSON
import 'package:http/http.dart' as http; // Package HTTP untuk request ke API

class TvService {
  // Base URL API Freetogames - semua endpoint berawal dari sini
  static const String _baseUrl = 'https://www.freetogame.com/api/games';

  // ============================================================
  // METHOD: fetchShows()
  // FUNGSI: Mengambil daftar semua games dari Freetogames
  // RETURN: List<Map<String, dynamic>> = daftar game dalam format Map/JSON
  // ============================================================
  static Future<List<dynamic>> fetchShows() async {
    // Future = operasi async yang akan selesai di masa depan
    // async/await memungkinkan kita menunggu hasil tanpa memblokir UI

    try {
      // Buat HTTP GET request ke endpoint /games
      final response = await http.get(
        Uri.parse('$_baseUrl'), // Parse string URL menjadi objek Uri
      );

      // Cek apakah request berhasil (status code 200 = OK)
      if (response.statusCode == 200) {
        // response.body adalah string JSON dari server
        // json.decode() mengubah string JSON → List/Map Dart
        final List<dynamic> data = json.decode(response.body);

        // Cast setiap elemen menjadi Map<String, dynamic>
        // Map<String, dynamic> = dictionary/object dengan key String dan value apapun
        print("Data: $data");
        return data;
      } else {
        // Jika status bukan 200, lempar exception
        throw Exception('Gagal memuat games: ${response.statusCode}');
      }
    } catch (e) {
      // Catch semua error (network error, parse error, dll)
      throw Exception('Error oposeh: $e');
    }
  }

  // ============================================================
  // METHOD: fetchShowDetail(id)
  // FUNGSI: Mengambil detail satu show berdasarkan ID
  // PARAM:  id = ID show dari TVMaze
  // RETURN: Map<String, dynamic> = detail show dalam format Map
  // ============================================================
  static Future<Map<String, dynamic>> fetchShowDetail(int id) async {
    try {
      final response = await http.get(
        // Uri.parse('$_baseUrl?id=$id'), // Endpoint detail: /games/{id}
        Uri.parse('https://www.freetogame.com/api/game?id=$id'),
      );

      if (response.statusCode == 200) {
        // json.decode untuk single object menghasilkan Map, bukan List
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Gagal memuat detail game: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error apasih: $e');
    }
  }

  // ============================================================
  // HELPER: extractRating(show)
  // FUNGSI: Mengekstrak nilai rating dari data show
  //         Rating ada di show['rating']['average'] dan bisa null
  // ============================================================
  static double? extractRating(Map<String, dynamic> show) {
    // Operator ?. (null-safe) = akses field hanya jika tidak null
    // ['rating'] bisa null, ['average'] di dalamnya juga bisa null
    final ratingData = show['rating'];
    if (ratingData == null) return null;

    final avg = ratingData['average'];
    if (avg == null) return null;

    // Konversi ke double (API kadang mengirim int, kadang double)
    return (avg as num).toDouble();
  }

  // ============================================================
  // HELPER: extractImageUrl(show)
  // FUNGSI: Mengekstrak URL gambar dari data show
  //         Gambar ada di show['image']['medium'] dan bisa null
  // ============================================================
  static String? extractImageUrl(Map<String, dynamic> show) {
    final imageData = show['thumbnail'];
    if (imageData == null) return null;

    return imageData as String?;
  }

  // static List<String> extractImageUrl(Map<String, dynamic> show) {
  //   final imageUrl = show['thumbnail'];
  //   if (imageUrl == null) return [];

  //   // Cast List<dynamic> ke List<String>
  //   return [imageUrl as String];
  // }

  // ============================================================
  // HELPER: extractGenres(show)
  // FUNGSI: Mengekstrak daftar genre dari data show
  // ============================================================
  static List<String> extractGenres(Map<String, dynamic> show) {
    final genres = show['genres'];
    if (genres == null) return [];

    // Cast List<dynamic> ke List<String>
    return (genres as List<dynamic>).cast<String>();
  }

  // ============================================================
  // HELPER: cleanSummary(summary)
  // FUNGSI: Membersihkan HTML tags dari summary
  //         TVMaze mengembalikan summary dengan tag HTML seperti <p>, <b>, dll
  // ============================================================
  static String cleanSummary(String? summary) {
    if (summary == null) return 'Tidak ada deskripsi.';

    // Regex untuk menghapus semua HTML tags
    // <[^>]*> = pattern: dimulai <, diikuti karakter apapun kecuali >, diakhiri >
    return summary.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}
