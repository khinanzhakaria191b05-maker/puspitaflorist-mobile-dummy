import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../beranda/home_page.dart' show C;

/// Daftar semua produk dummy yang ditampilkan di halaman produk.
/// Setiap entri berisi nama, harga (format Rupiah), kategori, dan path gambar.
/// Ganti dengan data dari API/database pada implementasi sesungguhnya.
final List<Map<String, String>> semuaProduk = [
  {
    'nama': 'Bouquet Mawar Merah',
    'harga': 'Rp 150.000',
    'kategori': 'Hand Bouquet',
    'img': 'assets/images/img-produk/1.jpg',
  },
  {
    'nama': 'Glass Bag Peony',
    'harga': 'Rp 200.000',
    'kategori': 'Glass Bag',
    'img': 'assets/images/img-produk/2.jpg',
  },
  {
    'nama': 'Standing Flower Pink',
    'harga': 'Rp 350.000',
    'kategori': 'Standing Flower',
    'img': 'assets/images/img-produk/3.jpg',
  },
  {
    'nama': 'Flower Box Pastel',
    'harga': 'Rp 280.000',
    'kategori': 'Flower Box',
    'img': 'assets/images/img-produk/4.jpg',
  },
  {
    'nama': 'Buket Wisuda Elegance',
    'harga': 'Rp 175.000',
    'kategori': 'Hand Bouquet',
    'img': 'assets/images/img-produk/5.jpg',
  },
  {
    'nama': 'Event Decoration Set',
    'harga': 'Rp 1.500.000',
    'kategori': 'Event Decoration',
    'img': 'assets/images/img-produk/6.jpg',
  },
  {
    'nama': 'Bunga Papan Duka',
    'harga': 'Rp 500.000',
    'kategori': 'Bunga Papan',
    'img': 'assets/images/img-produk/7.jpg',
  },
  {
    'nama': 'Bouquet Matahari',
    'harga': 'Rp 130.000',
    'kategori': 'Hand Bouquet',
    'img': 'assets/images/img-produk/8.jpg',
  },
  {
    'nama': 'Dekorasi Pernikahan',
    'harga': 'Rp 3.500.000',
    'kategori': 'Event Decoration',
    'img': 'assets/images/img-produk/9.jpg',
  },
];

/// Halaman katalog produk yang menampilkan semua produk dalam tampilan grid 2 kolom.
/// Setiap kartu memiliki foto, nama, harga, badge kategori, dan tombol "PESAN".
class ProdukPage extends StatelessWidget {
  const ProdukPage({super.key});

  /// Membangun tampilan halaman produk dengan AppBar berlogo,
  /// heading terpusat, grid kartu produk, dan tombol kembali ke beranda.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.white,
      appBar: AppBar(
        backgroundColor: C.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: C.dark, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        // Logo teks dengan titik aksen berwarna gold
        title: RichText(
          text: TextSpan(
            style: GoogleFonts.libreBaskerville(
              fontSize: 16,
              letterSpacing: 4,
              color: C.dark,
            ),
            children: const [
              TextSpan(text: 'PUSPITA FLORIST'),
              TextSpan(
                text: '.',
                style: TextStyle(color: C.gold, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // ── Heading ───────────────────────────────────────────
            // Judul terpusat dengan garis aksen gold di bawahnya
            Center(
              child: Column(
                children: [
                  Text(
                    'PRODUK KAMI',
                    style: GoogleFonts.libreBaskerville(
                      fontSize: 24,
                      letterSpacing: 3,
                      color: C.dark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(width: 50, height: 2, color: C.gold),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ── Grid Produk ───────────────────────────────────────
            // GridView 2 kolom dengan aspect ratio portrait (0.68).
            // shrinkWrap + NeverScrollableScrollPhysics agar tidak konflik
            // dengan SingleChildScrollView yang membungkusnya.
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio:
                    0.68, // Kartu lebih tinggi dari lebar (portrait)
              ),
              itemCount: semuaProduk.length,
              // Setiap item dirender sebagai _ProdukDetailCard
              itemBuilder: (_, i) => _ProdukDetailCard(
                produk: semuaProduk[i],
                // Saat tombol PESAN ditekan, tampilkan SnackBar konfirmasi
                // (ganti dengan logika tambah ke keranjang sesungguhnya)
                onPesan: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${semuaProduk[i]['nama']} ditambahkan ke keranjang!',
                      style: GoogleFonts.montserrat(color: C.white),
                    ),
                    backgroundColor: C.dark,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // ── Tombol Kembali ────────────────────────────────────
            // Tombol outline untuk kembali ke halaman sebelumnya (beranda)
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: C.purple, width: 1.5),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  '← KEMBALI KE BERANDA',
                  style: GoogleFonts.montserrat(
                    color: C.purple,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Produk Detail Card ────────────────────────────────────────────
/// Widget kartu produk yang menampilkan foto, badge kategori overlay,
/// nama produk, harga, dan tombol "PESAN" di bagian bawah.
/// Digunakan sebagai item dalam GridView di [ProdukPage].
class _ProdukDetailCard extends StatelessWidget {
  /// Data produk berupa Map dengan key: 'nama', 'harga', 'kategori', 'img'.
  final Map<String, String> produk;

  /// Callback yang dipanggil saat tombol "PESAN" ditekan.
  final VoidCallback onPesan;

  const _ProdukDetailCard({required this.produk, required this.onPesan});

  /// Membangun kartu produk dengan dua bagian utama:
  /// 1. Thumbnail foto (Expanded) dengan badge kategori overlay di pojok kiri atas
  /// 2. Panel info (Padding) berisi nama, harga, dan tombol PESAN
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.border),
        // Shadow tipis untuk efek kartu melayang
        boxShadow: [
          BoxShadow(
            color: C.purple.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Bagian 1: Thumbnail foto produk ──────────────────
          // Menggunakan Expanded agar foto mengisi sisa ruang kartu
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Foto produk dengan sudut atas membulat
                // Fallback ke warna lightBg jika gambar gagal dimuat
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Image.asset(
                    produk['img']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: C.lightBg),
                  ),
                ),
                // Badge kategori semi-transparan di atas foto (overlay)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: C.dark.withValues(alpha: .7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      produk['kategori']!,
                      style: GoogleFonts.montserrat(
                        color: C.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bagian 2: Info produk dan tombol pesan ────────────
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama produk, maks 2 baris dengan ellipsis jika terlalu panjang
                Text(
                  produk['nama']!,
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 12,
                    color: C.dark,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                // Harga produk ditampilkan dengan warna gold
                Text(
                  produk['harga']!,
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: C.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                // Tombol PESAN dengan ikon keranjang, lebar penuh
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: onPesan,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: C.purple,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: C.white,
                            size: 11,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'PESAN',
                            style: GoogleFonts.montserrat(
                              color: C.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
