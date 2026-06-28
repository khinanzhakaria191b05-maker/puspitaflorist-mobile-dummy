import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../beranda/home_page.dart' show C;

/// Daftar semua kategori produk yang tersedia di toko Puspita Florist.
/// Digunakan sebagai sumber data untuk GridView pada [KategoriPage].
final List<String> semuaKategori = [
  'Hand Bouquet',
  'Flower Box',
  'Standing Flower',
  'Glass Bag',
  'Event Decoration',
  'Bunga Papan',
  'Buket Wisuda',
  'Dekorasi Pernikahan',
  'Rangkaian Meja',
];

/// Halaman yang menampilkan seluruh kategori produk dalam tampilan grid.
/// Setiap kartu kategori dapat ditekan untuk navigasi ke produk terkait.
class KategoriPage extends StatelessWidget {
  const KategoriPage({super.key});

  /// Membangun tampilan halaman kategori dengan AppBar berlogo,
  /// heading judul, grid kartu kategori, dan tombol kembali ke beranda.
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
            // ── Heading ───────────────────────────────────────────
            const SizedBox(height: 10),
            Text(
              'Semua Kategori',
              style: GoogleFonts.libreBaskerville(
                fontSize: 24,
                letterSpacing: 2,
                color: C.dark,
              ),
            ),
            const SizedBox(height: 8),
            // Garis aksen dekoratif di bawah judul
            Container(
              width: 60,
              height: 3,
              decoration: BoxDecoration(
                color: C.purple,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 30),

            // ── Grid Kategori ─────────────────────────────────────
            // GridView dengan 2 kolom, tidak dapat di-scroll sendiri
            // karena sudah dibungkus oleh SingleChildScrollView di atas.
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
              ),
              itemCount: semuaKategori.length,
              // Setiap item dirender sebagai _KategoriSoftCard dengan nomor urut
              itemBuilder: (_, i) => _KategoriSoftCard(
                number: '${(i + 1).toString().padLeft(2, '0')}',
                name: semuaKategori[i],
                // Saat ditekan, tampilkan SnackBar nama kategori
                // (ganti dengan navigasi ke halaman produk kategori)
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Kategori: ${semuaKategori[i]}',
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

// ─── Soft Card Kategori ────────────────────────────────────────────
/// Widget kartu kategori interaktif dengan efek tekan (press state).
/// Menampilkan nomor urut, nama kategori, dan ikon panah.
/// Warna latar, border, dan ikon berubah secara animasi saat ditekan.
class _KategoriSoftCard extends StatefulWidget {
  final String number; // Nomor urut dengan format dua digit, misal "01"
  final String name; // Nama kategori yang ditampilkan pada kartu
  final VoidCallback onTap;

  const _KategoriSoftCard({
    required this.number,
    required this.name,
    required this.onTap,
  });

  @override
  State<_KategoriSoftCard> createState() => _KategoriSoftCardState();
}

class _KategoriSoftCardState extends State<_KategoriSoftCard> {
  /// Menyimpan state apakah kartu sedang ditekan atau tidak.
  /// Digunakan untuk mengubah tampilan visual secara animasi.
  bool _pressed = false;

  /// Membangun kartu dengan GestureDetector untuk mendeteksi press state,
  /// dan AnimatedContainer untuk transisi warna/shadow yang halus (200ms).
  ///
  /// Saat [_pressed] = true:
  /// - Latar berubah lebih gelap
  /// - Border berubah ke warna gold
  /// - Shadow muncul dengan blur lebih besar
  /// - Nomor dan teks berubah ke warna lebih terang/purple
  /// - Lingkaran ikon terisi warna purple, ikon berubah putih
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      // Aktifkan _pressed saat jari mulai menyentuh
      onTapDown: (_) => setState(() => _pressed = true),
      // Nonaktifkan _pressed saat jari diangkat setelah tap
      onTapUp: (_) => setState(() => _pressed = false),
      // Nonaktifkan _pressed jika gesture dibatalkan (misal jari geser keluar)
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Latar lebih gelap saat ditekan
          color: _pressed ? const Color(0xFFEBD5E4) : const Color(0xFFF2E6EF),
          borderRadius: BorderRadius.circular(18),
          // Border berubah ke gold saat ditekan
          border: Border.all(
            color: _pressed ? C.gold : const Color(0xFFD4A8C0),
            width: 1,
          ),
          // Shadow hanya muncul saat kartu ditekan
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: C.purple.withValues(alpha: .13),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nomor urut besar sebagai elemen dekoratif
            Text(
              widget.number,
              style: GoogleFonts.libreBaskerville(
                fontSize: 32,
                // Warna nomor lebih terang saat ditekan
                color: _pressed
                    ? const Color(0xFFC490B0)
                    : const Color(0xFFDDB8CC),
              ),
            ),
            const SizedBox(height: 4),
            // Nama kategori, maks 2 baris dengan ellipsis jika terlalu panjang
            Text(
              widget.name,
              style: GoogleFonts.libreBaskerville(
                fontSize: 12,
                // Teks berubah ke purple saat ditekan
                color: _pressed ? C.purple : const Color(0xFF4A1F38),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            // Ikon panah di pojok kanan bawah
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Lingkaran ikon dengan animasi fill saat ditekan
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD4A8C0)),
                    // Terisi purple saat ditekan, transparan saat tidak
                    color: _pressed ? C.purple : Colors.transparent,
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 11,
                    // Ikon putih saat ditekan (kontras dengan purple), gold saat normal
                    color: _pressed ? C.white : C.gold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
