// ============================================================
// FILE: lib/models/favorite_show.dart
// FUNGSI: Model data untuk show yang difavoritkan
//         Disimpan menggunakan Hive (database lokal)
// ============================================================

import 'package:hive/hive.dart';

// Anotasi ini memberitahu Hive bahwa class ini bisa disimpan
// typeId: 0 adalah ID unik untuk tipe data ini (tidak boleh sama dengan model lain)
part 'favorite_show.g.dart'; // File ini akan di-generate otomatis oleh hive_generator

@HiveType(typeId: 0)
class FavoriteShow extends HiveObject {
  // @HiveField(index) menandai field yang akan disimpan oleh Hive
  // Index harus unik di dalam satu class dan tidak boleh diubah setelah data tersimpan

  @HiveField(0)
  final int id; // ID unik dari TVMaze

  @HiveField(1)
  final String name; // Nama/judul show

  @HiveField(2)
  final String? imageUrl; // URL gambar (nullable karena mungkin tidak ada)

  @HiveField(3)
  final double? rating; // Rating show (nullable karena mungkin tidak ada)

  // Constructor
  FavoriteShow({
    required this.id,
    required this.name,
    this.imageUrl,
    this.rating,
  });
}

// ============================================================
// CATATAN PENTING:
// Setelah membuat file ini, kamu perlu menjalankan command:
//   flutter pub run build_runner build
// Ini akan men-generate file favorite_show.g.dart secara otomatis
// File .g.dart berisi kode adapter untuk Hive
// ============================================================
