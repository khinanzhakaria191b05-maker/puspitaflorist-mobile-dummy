import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Warna (disamakan dengan tema) ───────────────────────────────────
/// Kelas konstanta warna yang digunakan di seluruh halaman riwayat pesanan.
/// Setiap grup warna mewakili satu status pesanan (pending, proses, selesai, batal).
class _C {
  static const purple = Color(0xFF6A1E55);
  static const dark = Color(0xFF3B1C32);
  static const charcoal = Color(0xFF2C2C2A);
  static const white = Color(0xFFFFFFFF);
  static const rose = Color(0xFFFDF6FA);
  static const border = Color(0xFFF1E9ED);
  static const gray = Color(0xFF9CA3AF);
  static const gold = Color(0xFFA64D79);

  // Warna untuk status pending (latar rose, teks purple)
  static const pendingBg = Color(0xFFFDF6FA);
  static const pendingFg = purple;
  static const pendingBorder = border;

  // Warna untuk status proses (latar ungu muda, teks ungu tua)
  static const prosesBg = Color(0xFFEDE9FE);
  static const prosesFg = Color(0xFF5B21B6);
  static const prosesBorder = Color(0xFFDDD6FE);

  // Warna untuk status selesai (latar hijau muda, teks hijau tua)
  static const selesaiBg = Color(0xFFD1FAE5);
  static const selesaiFg = Color(0xFF065F46);
  static const selesaiBorder = Color(0xFF6EE7B7);

  // Warna untuk status batal (latar merah muda, teks merah tua)
  static const batalBg = Color(0xFFFEE2E2);
  static const batalFg = Color(0xFF991B1B);
  static const batalBorder = Color(0xFFFCA5A5);

  // Warna tombol bayar (amber/kuning, teks charcoal)
  static const payBg = Color(0xFFFBBF24);
  static const payFg = charcoal;
}

// ─── Model dummy ───────────────────────────────────────────────────
/// Model data untuk satu entri riwayat pesanan.
/// [status] dapat berisi: 'pending' | 'proses' | 'kirim' | 'selesai' | 'batal'.
/// [noResi] bersifat opsional dan hanya tersedia setelah pesanan dikirim.
class HistoryOrder {
  final String id;
  final DateTime tanggal;
  final int totalBayar;
  final String status;
  final String? noResi;

  const HistoryOrder({
    required this.id,
    required this.tanggal,
    required this.totalBayar,
    required this.status,
    this.noResi,
  });
}

// ─── OrderHistoryPage ────────────────────────────────────────────────
/// Halaman daftar riwayat pesanan pengguna.
/// Menampilkan semua pesanan dalam bentuk kartu dengan status dan aksi masing-masing.
class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  /// Data dummy daftar pesanan yang mensimulasikan respons dari server.
  /// Setiap pesanan memiliki status yang berbeda untuk keperluan preview UI.
  late List<HistoryOrder> _orders = [
    HistoryOrder(
      id: 'PF-10231',
      tanggal: DateTime.now().subtract(const Duration(minutes: 20)),
      totalBayar: 270000,
      status: 'pending',
    ),
    HistoryOrder(
      id: 'PF-10220',
      tanggal: DateTime.now().subtract(const Duration(hours: 5)),
      totalBayar: 350000,
      status: 'proses',
    ),
    HistoryOrder(
      id: 'PF-10198',
      tanggal: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      totalBayar: 185000,
      status: 'kirim',
      noResi: 'JNE0234819273',
    ),
    HistoryOrder(
      id: 'PF-10150',
      tanggal: DateTime.now().subtract(const Duration(days: 4)),
      totalBayar: 420000,
      status: 'selesai',
      noResi: 'JNE0291837461',
    ),
    HistoryOrder(
      id: 'PF-10102',
      tanggal: DateTime.now().subtract(const Duration(days: 9)),
      totalBayar: 150000,
      status: 'batal',
    ),
  ];

  /// Mengonversi nilai integer ke format Rupiah dengan pemisah titik.
  /// Contoh: 270000 → "270.000"
  String _rupiah(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buffer.write('.');
    }
    return buffer.toString();
  }

  /// Memformat objek DateTime menjadi string yang mudah dibaca.
  /// Contoh output: "28 Jun 2026  09:45"
  String _formatTanggal(DateTime dt) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${bulan[dt.month - 1]} ${dt.year}  $hh:$mm';
  }

  /// Menampilkan pesan SnackBar bergaya floating di bagian bawah layar.
  /// Parameter [color] opsional untuk mengubah warna latar SnackBar.
  void _showSnack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.montserrat(color: _C.white)),
        backgroundColor: color ?? _C.dark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Dipanggil saat tombol "DETAIL" ditekan pada sebuah kartu pesanan.
  /// Saat ini menampilkan SnackBar simulasi; ganti dengan navigasi ke halaman detail.
  void _onDetail(HistoryOrder order) {
    _showSnack('Navigasi ke detail pesanan #${order.id}...');
  }

  /// Dipanggil saat tombol "BAYAR" ditekan pada pesanan berstatus pending.
  /// Saat ini menampilkan SnackBar simulasi; ganti dengan navigasi ke PaymentPage.
  void _onBayar(HistoryOrder order) {
    _showSnack('Navigasi ke halaman pembayaran #${order.id}...');
  }

  /// Dipanggil saat tombol "BATAL" ditekan pada pesanan berstatus pending.
  /// Menampilkan dialog konfirmasi sebelum benar-benar membatalkan pesanan.
  /// Jika dikonfirmasi, status pesanan diubah menjadi 'batal' di dalam state.
  void _onBatal(HistoryOrder order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _C.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Batalkan Pesanan?',
          style: GoogleFonts.libreBaskerville(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _C.charcoal,
          ),
        ),
        content: Text(
          'Pesanan yang dibatalkan tidak dapat dipulihkan kembali.',
          style: GoogleFonts.montserrat(fontSize: 12, color: _C.gray),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          // Tombol batal dialog — pesanan tetap disimpan
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'TIDAK, SIMPAN',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _C.gray,
              ),
            ),
          ),
          // Tombol konfirmasi pembatalan pesanan
          GestureDetector(
            onTap: () {
              Navigator.pop(ctx);
              // Perbarui status pesanan yang sesuai menjadi 'batal'
              setState(() {
                final idx = _orders.indexWhere((o) => o.id == order.id);
                if (idx != -1) {
                  _orders[idx] = HistoryOrder(
                    id: order.id,
                    tanggal: order.tanggal,
                    totalBayar: order.totalBayar,
                    status: 'batal',
                    noResi: order.noResi,
                  );
                }
              });
              _showSnack('Pesanan #${order.id} dibatalkan', color: _C.gold);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: _C.purple,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                'YA, BATALKAN',
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _C.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Membangun tampilan utama halaman dengan AppBar, header teks,
  /// garis dekoratif, dan daftar kartu pesanan (atau empty state jika kosong).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.white,
      appBar: AppBar(
        backgroundColor: _C.white,
        elevation: 0,
        foregroundColor: _C.charcoal,
        title: Text(
          'Riwayat Pesanan',
          style: GoogleFonts.libreBaskerville(fontSize: 17, color: _C.charcoal),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            'HISTORY',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: _C.purple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Riwayat Pesanan',
            style: GoogleFonts.libreBaskerville(
              fontSize: 22,
              letterSpacing: 1,
              color: _C.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          // Aksen garis dekoratif di bawah judul
          Container(
            width: 60,
            height: 3,
            decoration: BoxDecoration(
              color: _C.purple,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Tampilkan empty state jika tidak ada pesanan,
          // atau render daftar kartu pesanan jika ada data
          if (_orders.isEmpty)
            _buildEmptyState()
          else
            ..._orders.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _OrderHistoryCard(
                  order: o,
                  rupiah: _rupiah,
                  tanggal: _formatTanggal(o.tanggal),
                  onDetail: () => _onDetail(o),
                  onBayar: () => _onBayar(o),
                  onBatal: () => _onBatal(o),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Membangun tampilan empty state yang ditampilkan ketika daftar pesanan kosong.
  /// Menampilkan ikon receipt dan pesan informatif kepada pengguna.
  Widget _buildEmptyState() => Container(
    padding: const EdgeInsets.symmetric(vertical: 60),
    alignment: Alignment.center,
    child: Column(
      children: [
        Icon(Icons.receipt_long_outlined, size: 40, color: _C.gray),
        const SizedBox(height: 12),
        Text(
          'Belum ada history pesanan.',
          style: GoogleFonts.montserrat(fontSize: 13, color: _C.gray),
        ),
      ],
    ),
  );
}

// ─── Kartu item history ────────────────────────────────────────────
/// Widget kartu yang merepresentasikan satu pesanan dalam daftar riwayat.
/// Menampilkan ID, tanggal, badge status, total bayar, nomor resi (jika ada),
/// dan tombol aksi yang muncul secara kondisional berdasarkan status pesanan.
class _OrderHistoryCard extends StatelessWidget {
  final HistoryOrder order;
  final String Function(int) rupiah;
  final String tanggal;
  final VoidCallback onDetail;
  final VoidCallback onBayar;
  final VoidCallback onBatal;

  const _OrderHistoryCard({
    required this.order,
    required this.rupiah,
    required this.tanggal,
    required this.onDetail,
    required this.onBayar,
    required this.onBatal,
  });

  /// Getter yang mengembalikan record berisi warna latar, warna teks,
  /// warna border, dan label teks sesuai status pesanan saat ini.
  /// Digunakan untuk mewarnai badge status secara dinamis.
  ({Color bg, Color fg, Color border, String label}) get _statusStyle {
    switch (order.status) {
      case 'pending':
        return (
          bg: _C.pendingBg,
          fg: _C.pendingFg,
          border: _C.pendingBorder,
          label: 'Pending',
        );
      case 'proses':
        return (
          bg: _C.prosesBg,
          fg: _C.prosesFg,
          border: _C.prosesBorder,
          label: 'Proses',
        );
      case 'kirim':
        // Status 'kirim' menggunakan palet warna yang sama dengan 'proses'
        return (
          bg: _C.prosesBg,
          fg: _C.prosesFg,
          border: _C.prosesBorder,
          label: 'Kirim',
        );
      case 'selesai':
        return (
          bg: _C.selesaiBg,
          fg: _C.selesaiFg,
          border: _C.selesaiBorder,
          label: 'Selesai',
        );
      case 'batal':
        return (
          bg: _C.batalBg,
          fg: _C.batalFg,
          border: _C.batalBorder,
          label: 'Batal',
        );
      default:
        // Fallback ke gaya pending untuk status yang tidak dikenali
        return (
          bg: _C.pendingBg,
          fg: _C.pendingFg,
          border: _C.pendingBorder,
          label: order.status,
        );
    }
  }

  /// Membangun tampilan kartu pesanan dengan struktur:
  /// 1. Header (ID pesanan + badge status)
  /// 2. Garis pemisah
  /// 3. Info total bayar dan nomor resi (jika ada)
  /// 4. Tombol aksi (Detail selalu muncul; Bayar & Batal hanya untuk status pending)
  @override
  Widget build(BuildContext context) {
    final s = _statusStyle;
    final isPending = order.status == 'pending';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Bagian 1: Header kartu ──────────────────────────────
          // ID pesanan + tanggal di kiri, badge status di kanan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${order.id}',
                      style: GoogleFonts.libreBaskerville(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _C.purple,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tanggal,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: _C.gray,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge status dengan warna dinamis dari _statusStyle
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: s.bg,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: s.border),
                ),
                child: Text(
                  s.label,
                  style: GoogleFonts.montserrat(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: s.fg,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          // ── Bagian 2: Garis pemisah ─────────────────────────────
          Container(height: 1, color: _C.border),
          const SizedBox(height: 12),

          // ── Bagian 3: Info total bayar dan nomor resi ───────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kolom total bayar (selalu ditampilkan)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL BAYAR',
                      style: GoogleFonts.montserrat(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _C.gray,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Rp ${rupiah(order.totalBayar)}',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _C.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
              // Kolom nomor resi (hanya tampil jika tersedia)
              if (order.noResi != null)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NO. RESI',
                        style: GoogleFonts.montserrat(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: _C.gray,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        order.noResi!,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(
                            0xFF2563EB,
                          ), // Biru untuk nomor resi agar mudah dikenali
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Bagian 4: Tombol aksi ───────────────────────────────
          // Tombol "BATAL" dan "BAYAR" hanya muncul untuk status pending.
          // Tombol "DETAIL" selalu ditampilkan di semua status.
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (isPending)
                _SmallButton(
                  label: 'BATAL',
                  filled: false,
                  color: _C.gold,
                  onTap: onBatal,
                ),
              if (isPending)
                _SmallButton(
                  label: 'BAYAR',
                  filled: true,
                  color: _C.payBg,
                  textColor: _C.payFg,
                  onTap: onBayar,
                ),
              _SmallButton(
                label: 'DETAIL',
                filled: true,
                color: _C.purple,
                onTap: onDetail,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Tombol kecil reusable ─────────────────────────────────────────
/// Widget tombol kecil bergaya pill yang dapat dikonfigurasi sebagai
/// solid (filled) atau outline. Digunakan untuk tombol aksi pada kartu pesanan.
class _SmallButton extends StatelessWidget {
  final String label;
  final bool filled; // true = solid, false = outline
  final Color color; // Warna utama tombol
  final Color?
  textColor; // Warna teks kustom (opsional, default putih untuk filled)
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.filled,
    required this.color,
    required this.onTap,
    this.textColor,
  });

  /// Membangun tampilan tombol kecil:
  /// - [filled] = true  → latar berwarna [color], teks [textColor] atau putih
  /// - [filled] = false → latar putih, border [color], teks [color]
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: filled ? color : _C.white,
          borderRadius: BorderRadius.circular(50),
          border: filled ? null : Border.all(color: color, width: 1.5),
        ),
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            // Jika solid: gunakan textColor jika ada, fallback ke putih.
            // Jika outline: gunakan warna border sebagai warna teks.
            color: filled ? (textColor ?? _C.white) : color,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
