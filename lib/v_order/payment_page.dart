import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'history_page.dart';
import 'order_model.dart';

// ─── Warna (disamakan dengan tema) ───────────────────────────────────
/// Kelas konstanta warna yang digunakan secara konsisten di seluruh halaman.
class _C {
  static const purple = Color(0xFF6A1E55);
  static const dark = Color(0xFF3B1C32);
  static const charcoal = Color(0xFF2C2C2A);
  static const white = Color(0xFFFFFFFF);
  static const rose = Color(0xFFFDF6FA);
  static const border = Color(0xFFF1E9ED);
  static const gray = Color(0xFF9CA3AF);
  static const gold = Color(0xFFA64D79);
  static const green = Color(0xFF22C55E);
  static const greenBg = Color(0xFFF0FDF4);
  static const greenBorder = Color(0xFFBBF7D0);
  static const greenDark = Color(0xFF15803D);
  static const amber = Color(0xFFF59E0B);
  static const amberBg = Color(0xFFFFFBEB);
  static const amberBorder = Color(0xFFFDE68A);
}

// ─── PaymentPage ──────────────────────────────────────────────────────
/// Halaman ringkasan pembayaran yang menampilkan daftar produk,
/// rincian biaya, dan tombol aksi sesuai status pesanan.
class PaymentPage extends StatefulWidget {
  final Order order;

  const PaymentPage({super.key, required this.order});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late Order _order;

  /// Inisialisasi state dengan data order yang diterima dari widget.
  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  /// Mengonversi nilai integer ke format mata uang Rupiah dengan pemisah titik.
  /// Contoh: 150000 → "150.000"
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

  /// Menghitung subtotal harga semua item dalam pesanan
  /// (harga per item × jumlah quantity).
  int get _subtotal =>
      _order.items.fold(0, (sum, i) => sum + i.harga * i.quantity);

  /// Menghitung total akhir dengan menjumlahkan subtotal dan biaya ongkos kirim.
  int get _total => _subtotal + _order.biayaOngkir;

  /// Dipanggil saat tombol "Bayar Sekarang" ditekan.
  /// Mengubah status order menjadi 'pending' lalu membuka simulator Midtrans.
  void _onBayarSekarang() {
    setState(() {
      _order = Order(
        items: _order.items,
        biayaOngkir: _order.biayaOngkir,
        kurir: _order.kurir,
        layananOngkir: _order.layananOngkir,
        estimasiOngkir: _order.estimasiOngkir,
        status: 'pending',
      );
    });

    _showMidtransSimulator();
  }

  /// Menampilkan bottom sheet simulator Midtrans sebagai antarmuka pembayaran demo.
  /// Menyediakan tiga opsi: sukses, pending, dan tutup.
  void _showMidtransSimulator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MidtransSimulatorSheet(
        total: _total,
        rupiah: _rupiah,
        onSuccess: () {
          Navigator.pop(context);
          _simulatePaymentSuccess();
        },
        onPending: () => Navigator.pop(context),
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  /// Mensimulasikan pembayaran berhasil dengan mengubah status order menjadi 'paid'.
  void _simulatePaymentSuccess() {
    setState(() {
      _order = Order(
        items: _order.items,
        biayaOngkir: _order.biayaOngkir,
        kurir: _order.kurir,
        layananOngkir: _order.layananOngkir,
        estimasiOngkir: _order.estimasiOngkir,
        status: 'paid',
      );
    });
  }

  /// Dipanggil saat tombol "Cek Status Pembayaran" ditekan.
  /// Jika status masih pending, langsung simulasikan pembayaran berhasil.
  void _onCekStatus() {
    if (_order.status == 'pending') {
      _simulatePaymentSuccess();
    }
  }

  /// Membangun tampilan utama halaman dengan AppBar dan ListView berisi
  /// header, banner status, tabel produk, ringkasan biaya, dan tombol aksi.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.white,
      appBar: AppBar(
        backgroundColor: _C.white,
        elevation: 0,
        foregroundColor: _C.charcoal,
        title: Text(
          'Ringkasan Pembayaran',
          style: GoogleFonts.libreBaskerville(fontSize: 17, color: _C.charcoal),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          // Header
          Text(
            'KERANJANG',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: _C.purple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ringkasan Pembayaran',
            style: GoogleFonts.libreBaskerville(
              fontSize: 22,
              letterSpacing: 1,
              color: _C.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 60,
            height: 3,
            decoration: BoxDecoration(
              color: _C.purple,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Status Banner
          if (_order.status == 'paid') _buildPaidBanner(),
          if (_order.status == 'pending') _buildPendingBanner(),

          // Tabel produk
          _buildProductTable(),
          const SizedBox(height: 20),

          // Rincian pembayaran
          _buildSummaryCard(),
          const SizedBox(height: 16),

          // Tombol aksi
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// Membangun banner hijau yang ditampilkan saat pembayaran berhasil (status: 'paid').
  /// Menampilkan ikon centang, judul, dan pesan konfirmasi kepada pengguna.
  Widget _buildPaidBanner() => Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      color: _C.greenBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _C.greenBorder),
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: _C.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: _C.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pembayaran Berhasil!',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _C.greenDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Pesanan kamu sedang menunggu konfirmasi admin. Cek riwayat pesanan untuk detailnya.',
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: Color(0xFF4B7A5B),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// Membangun banner kuning/amber yang ditampilkan saat pembayaran masih pending.
  /// Menampilkan ikon jam, judul, dan instruksi untuk menyelesaikan pembayaran.
  Widget _buildPendingBanner() => Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      color: _C.amberBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _C.amberBorder),
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: _C.amber,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.schedule, color: _C.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Menunggu Pembayaran',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF92400E),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Silakan selesaikan pembayaran. Klik "Cek Status Pembayaran" jika sudah membayar.',
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: Color(0xFF78502A),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// Membangun tabel produk dengan header kolom (Produk, Harga, Qty, Total)
  /// dan baris untuk setiap item dalam pesanan, termasuk gambar placeholder,
  /// nama produk, berat, harga satuan, jumlah, dan total per item.
  Widget _buildProductTable() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header tabel
          Container(
            color: _C.rose,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      'PRODUK',
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.purple,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'HARGA',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.purple,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'QTY',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.purple,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'TOTAL',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _C.purple,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Baris item pesanan
          ..._order.items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Container(
              decoration: BoxDecoration(
                color: _C.white,
                border: i < _order.items.length - 1
                    ? const Border(bottom: BorderSide(color: _C.border))
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Kolom Produk: thumbnail + nama + berat
                  Expanded(
                    flex: 4,
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _C.rose,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _C.border),
                          ),
                          child: const Icon(
                            Icons.local_florist,
                            color: _C.purple,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nama,
                                style: GoogleFonts.libreBaskerville(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _C.charcoal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Berat: ${item.berat} Gram',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  color: _C.gray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Kolom Harga satuan
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Rp ${_rupiah(item.harga)}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _C.charcoal,
                      ),
                    ),
                  ),
                  // Kolom Quantity dengan badge pill
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _C.rose,
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(color: _C.border),
                        ),
                        child: Text(
                          '${item.quantity}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _C.purple,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Kolom Total per item (harga × quantity)
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Rp ${_rupiah(item.harga * item.quantity)}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _C.purple,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Membangun kartu ringkasan pembayaran yang menampilkan subtotal,
  /// ongkos kirim beserta detail kurir, garis pemisah bergradasi,
  /// dan total akhir yang harus dibayar.
  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _C.rose,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rincian Pembayaran',
            style: GoogleFonts.libreBaskerville(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _C.charcoal,
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow('SUBTOTAL', 'Rp ${_rupiah(_subtotal)}'),
          _summaryRow(
            'ONGKOS KIRIM',
            'Rp ${_rupiah(_order.biayaOngkir)}',
            sub:
                '${_order.kurir.toUpperCase()} - ${_order.layananOngkir} (${_order.estimasiOngkir} Hari)',
          ),
          // Garis pemisah bergradasi antara subtotal dan total
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _C.purple.withValues(alpha: .3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Bayar',
                style: GoogleFonts.libreBaskerville(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _C.charcoal,
                ),
              ),
              Text(
                'Rp ${_rupiah(_total)}',
                style: GoogleFonts.libreBaskerville(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _C.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Membangun satu baris pada kartu ringkasan yang menampilkan label di kiri
  /// dan nilai di kanan. Parameter [sub] opsional untuk menambahkan teks kecil
  /// di bawah nilai utama (digunakan untuk detail kurir pada baris ongkir).
  Widget _summaryRow(String label, String value, {String? sub}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _C.gray,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _C.charcoal,
              ),
            ),
            if (sub != null)
              Text(
                sub,
                style: GoogleFonts.montserrat(fontSize: 10, color: _C.gray),
              ),
          ],
        ),
      ],
    ),
  );

  /// Membangun tombol aksi yang ditampilkan secara kondisional berdasarkan status order:
  /// - 'paid'    → tombol outline "Lihat Riwayat Pesanan"
  /// - 'pending' → tombol outline "Cek Status Pembayaran" + tombol "Bayar Sekarang"
  /// - 'cart'    → tombol "Bayar Sekarang"
  Widget _buildActionButtons() {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 10,
      runSpacing: 10,
      children: [
        // Tombol navigasi ke halaman riwayat pesanan (hanya muncul setelah paid)
        if (_order.status == 'paid')
          _OutlineButton(
            label: 'LIHAT RIWAYAT PESANAN',
            icon: Icons.history,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderHistoryPage()),
              );
            },
          ),
        // Tombol cek status hanya muncul saat status pending
        if (_order.status == 'pending')
          _OutlineButton(
            label: 'CEK STATUS PEMBAYARAN',
            icon: Icons.show_chart,
            onTap: _onCekStatus,
          ),

        // Tombol bayar muncul saat status cart atau pending
        if (_order.status == 'cart' || _order.status == 'pending')
          GestureDetector(
            onTap: _onBayarSekarang,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
              decoration: BoxDecoration(
                color: _C.purple,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: _C.purple.withValues(alpha: .25),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'BAYAR SEKARANG  →',
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _C.white,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Outline button ────────────────────────────────────────────────────
/// Widget tombol dengan garis tepi (outline) bergaya pill.
/// Digunakan untuk aksi sekunder seperti "Lihat Riwayat" dan "Cek Status".
class _OutlineButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _OutlineButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  /// Membangun tampilan tombol outline dengan ikon di kiri dan label teks.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: _C.purple, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: _C.purple),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _C.purple,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Midtrans Simulator (dummy) ─────────────────────────────────────
/// Bottom sheet simulator antarmuka pembayaran Midtrans untuk keperluan demo.
/// Menyediakan tiga skenario: pembayaran sukses, pembayaran pending, dan tutup.
class _MidtransSimulatorSheet extends StatelessWidget {
  final int total;
  final String Function(int) rupiah;
  final VoidCallback onSuccess;
  final VoidCallback onPending;
  final VoidCallback onClose;

  const _MidtransSimulatorSheet({
    required this.total,
    required this.rupiah,
    required this.onSuccess,
    required this.onPending,
    required this.onClose,
  });

  /// Membangun tampilan bottom sheet simulator Midtrans dengan
  /// logo simulasi, nominal pembayaran, dan tiga tombol aksi.
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          // Drag handle indicator
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: _C.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Badge simulasi Midtrans
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _C.purple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'MIDTRANS  (Simulator)',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _C.white,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Tampilan nominal yang harus dibayar
          Text(
            'Rp ${rupiah(total)}',
            style: GoogleFonts.libreBaskerville(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: _C.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Puspita Florist — Demo Payment',
            style: GoogleFonts.montserrat(fontSize: 12, color: _C.gray),
          ),
          const SizedBox(height: 28),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _simBtn('BAYAR (Sukses)', _C.purple, onSuccess),
                const SizedBox(height: 10),
                _simBtn('BAYAR (Pending)', _C.amber, onPending),
                const SizedBox(height: 10),
                _simBtn('TUTUP', _C.gray, onClose, outlined: true),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Membangun tombol simulasi dengan warna dan gaya yang dapat dikonfigurasi.
  /// Parameter [outlined] menentukan apakah tombol bergaya outline atau solid.
  Widget _simBtn(
    String label,
    Color color,
    VoidCallback onTap, {
    bool outlined = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: outlined ? _C.white : color,
          borderRadius: BorderRadius.circular(50),
          border: outlined ? Border.all(color: color, width: 1.5) : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: outlined ? color : _C.white,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

// ─── ShippingCost & ShippingPage ──────────────────────────────────────
/// Model data untuk satu opsi layanan pengiriman dari kurir tertentu.
/// Menyimpan nama layanan, biaya, dan estimasi waktu tiba (etd).
class ShippingCost {
  final String service;
  final int cost;
  final String etd;
  ShippingCost({required this.service, required this.cost, required this.etd});
}

/// Halaman pemilihan pengiriman yang memungkinkan pengguna memilih provinsi,
/// kota, dan kurir, lalu mengecek ongkos kirim sebelum lanjut ke pembayaran.
class ShippingPage extends StatefulWidget {
  final int totalHarga;
  final int totalBerat;
  final List<OrderItem> orderItems;

  const ShippingPage({
    super.key,
    required this.totalHarga,
    required this.totalBerat,
    required this.orderItems,
  });

  @override
  State<ShippingPage> createState() => _ShippingPageState();
}

class _ShippingPageState extends State<ShippingPage> {
  /// Daftar kota berdasarkan provinsi beserta ID kota masing-masing.
  final Map<String, List<Map<String, String>>> _citiesByProvince = {
    'DKI Jakarta': [
      {'id': '151', 'name': 'Jakarta Selatan'},
      {'id': '152', 'name': 'Jakarta Pusat'},
      {'id': '153', 'name': 'Jakarta Barat'},
      {'id': '154', 'name': 'Jakarta Timur'},
      {'id': '155', 'name': 'Jakarta Utara'},
    ],
    'Jawa Barat': [
      {'id': '55', 'name': 'Kota Bekasi'},
      {'id': '79', 'name': 'Kota Bandung'},
      {'id': '17', 'name': 'Kota Bogor'},
      {'id': '63', 'name': 'Kota Depok'},
    ],
    'Banten': [
      {'id': '457', 'name': 'Kota Tangerang'},
      {'id': '458', 'name': 'Kota Tangerang Selatan'},
    ],
    'Jawa Tengah': [
      {'id': '399', 'name': 'Kota Semarang'},
      {'id': '53', 'name': 'Kota Surakarta (Solo)'},
    ],
    'Jawa Timur': [
      {'id': '444', 'name': 'Kota Surabaya'},
      {'id': '256', 'name': 'Kota Malang'},
    ],
  };

  /// Kumpulan ID kota yang termasuk dalam area layanan Jabodetabek
  /// (Jakarta, Bogor, Depok, Tangerang, Bekasi).
  static const Set<String> _jabodetabekCityIds = {
    '151', '152', '153', '154', '155', // Jakarta
    '55', // Bekasi
    '17', // Bogor
    '63', // Depok
    '457', '458', // Tangerang
  };

  /// Daftar nama kurir yang tersedia untuk pengiriman reguler.
  final List<String> _couriers = const ['JNE', 'POS', 'TIKI'];

  String? _selectedProvince;
  String? _selectedCityId;
  String? _selectedCourier;
  final _kodePosCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();

  List<ShippingCost> _costs = [];
  bool _hasSearched = false;
  String? _selectedKey;
  ShippingCost? _selectedCost;
  String? _selectedCourierName;

  /// Membersihkan TextEditingController saat widget dihapus dari tree.
  @override
  void dispose() {
    _kodePosCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  /// Mengembalikan true jika kota yang dipilih termasuk dalam area Jabodetabek,
  /// sehingga opsi kurir Puspita Florist tersedia.
  bool get _isPuspitaAvailable =>
      _selectedCityId != null && _jabodetabekCityIds.contains(_selectedCityId);

  /// Mengembalikan daftar kota sesuai provinsi yang sedang dipilih.
  List<Map<String, String>> get _cityOptions =>
      _citiesByProvince[_selectedProvince] ?? [];

  /// Memvalidasi input form dan menjalankan pengecekan ongkir
  /// dengan menggunakan data dummy berdasarkan kurir yang dipilih.
  void _cekOngkir() {
    if (_selectedProvince == null ||
        _selectedCityId == null ||
        _selectedCourier == null) {
      _showSnack('Lengkapi provinsi, kota, dan kurir terlebih dahulu');
      return;
    }
    setState(() {
      _hasSearched = true;
      _selectedKey = null;
      _selectedCost = null;
      _costs = _dummyCostsFor(_selectedCourier!);
    });
  }

  /// Mengembalikan daftar opsi layanan dan biaya dummy untuk kurir tertentu.
  /// Data ini mensimulasikan respons dari API cek ongkir (misal: RajaOngkir).
  List<ShippingCost> _dummyCostsFor(String courier) {
    switch (courier) {
      case 'JNE':
        return [
          ShippingCost(service: 'OKE', cost: 18000, etd: '3-4 Hari'),
          ShippingCost(service: 'REG', cost: 20000, etd: '2-3 Hari'),
          ShippingCost(service: 'YES', cost: 35000, etd: '1 Hari'),
        ];
      case 'POS':
        return [
          ShippingCost(service: 'Standard', cost: 15000, etd: '4-5 Hari'),
          ShippingCost(service: 'Express', cost: 30000, etd: '1-2 Hari'),
        ];
      case 'TIKI':
        return [
          ShippingCost(service: 'ECO', cost: 17000, etd: '3-4 Hari'),
          ShippingCost(service: 'REG', cost: 22000, etd: '2-3 Hari'),
          ShippingCost(service: 'ONS', cost: 40000, etd: '1 Hari'),
        ];
      default:
        return [];
    }
  }

  /// Menyimpan opsi pengiriman yang dipilih pengguna ke state, lalu membuat
  /// objek Order dan menavigasi ke PaymentPage dengan data tersebut.
  void _pilihDanLanjut({
    required String key,
    required String courierName,
    required String service,
    required String etd,
    required int biaya,
  }) {
    setState(() {
      _selectedKey = key;
      _selectedCost = ShippingCost(service: service, cost: biaya, etd: etd);
      _selectedCourierName = courierName;
    });

    final order = Order(
      items: widget.orderItems,
      biayaOngkir: biaya,
      kurir: courierName,
      layananOngkir: service,
      estimasiOngkir: etd,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentPage(order: order)),
    );
  }

  /// Mengonversi nilai integer ke format Rupiah dengan pemisah titik.
  /// Sama seperti fungsi di PaymentPage, dipakai untuk tampilan biaya di kartu opsi.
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

  /// Menampilkan pesan SnackBar bergaya floating di bagian bawah layar.
  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.montserrat(color: _C.white)),
        backgroundColor: _C.dark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Membangun tampilan utama halaman dengan AppBar dan ListView berisi
  /// form pengiriman, banner info, seksi kurir Puspita (jika tersedia),
  /// dan hasil cek ongkir.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.white,
      appBar: AppBar(
        backgroundColor: _C.white,
        elevation: 0,
        foregroundColor: _C.charcoal,
        title: Text(
          'Pilih Pengiriman',
          style: GoogleFonts.libreBaskerville(fontSize: 17, color: _C.charcoal),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            'PENGIRIMAN',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: _C.purple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih Pengiriman',
            style: GoogleFonts.libreBaskerville(
              fontSize: 22,
              letterSpacing: 1,
              color: _C.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 60,
            height: 3,
            decoration: BoxDecoration(
              color: _C.purple,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          _buildForm(),
          if (_selectedCityId != null && !_isPuspitaAvailable)
            _buildInfoBanner(),
          if (_isPuspitaAvailable) ...[_divider(), _buildPuspitaSection()],
          if (_hasSearched && _costs.isNotEmpty) ...[
            _divider(),
            _buildCostResults(),
          ],
        ],
      ),
    );
  }

  /// Membangun garis pemisah bergradasi untuk memisahkan antar seksi pada halaman.
  Widget _divider() => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 24),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.transparent,
          _C.purple.withValues(alpha: .3),
          Colors.transparent,
        ],
      ),
    ),
  );

  /// Membangun form input pengiriman yang berisi dropdown provinsi, kota,
  /// dan kurir, field kode pos, field alamat, serta tombol "Cek Ongkir".
  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _C.rose,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fieldLabel('Provinsi Tujuan'),
          _dropdown<String>(
            value: _selectedProvince,
            hint: 'Pilih Provinsi',
            items: _citiesByProvince.keys
                .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                .toList(),
            onChanged: (v) => setState(() {
              _selectedProvince = v;
              _selectedCityId = null; // Reset kota saat provinsi berubah
              _hasSearched = false;
              _costs = [];
            }),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Kota Tujuan'),
          _dropdown<String>(
            value: _selectedCityId,
            hint: 'Pilih Kota',
            items: _cityOptions
                .map(
                  (c) =>
                      DropdownMenuItem(value: c['id'], child: Text(c['name']!)),
                )
                .toList(),
            // Dropdown kota dinonaktifkan jika belum memilih provinsi
            onChanged: _selectedProvince == null
                ? null
                : (v) => setState(() {
                    _selectedCityId = v;
                    _hasSearched = false;
                    _costs = [];
                  }),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Kurir'),
          _dropdown<String>(
            value: _selectedCourier,
            hint: 'Pilih Kurir',
            items: _couriers
                .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                .toList(),
            onChanged: (v) => setState(() => _selectedCourier = v),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Kode Pos'),
          TextField(
            controller: _kodePosCtrl,
            keyboardType: TextInputType.number,
            style: GoogleFonts.montserrat(fontSize: 13, color: _C.charcoal),
            decoration: _inputDecoration('Masukkan kode pos'),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Alamat'),
          TextField(
            controller: _alamatCtrl,
            maxLines: 3,
            style: GoogleFonts.montserrat(fontSize: 13, color: _C.charcoal),
            decoration: _inputDecoration('Masukkan alamat lengkap...'),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: _cekOngkir,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _C.purple,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  'CEK ONGKIR  →',
                  style: GoogleFonts.montserrat(
                    color: _C.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Membangun label teks uppercase untuk setiap field dalam form.
  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text.toUpperCase(),
      style: GoogleFonts.montserrat(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: _C.purple,
        letterSpacing: 0.8,
      ),
    ),
  );

  /// Mengembalikan dekorasi input standar yang digunakan pada TextField.
  /// Menggunakan border rounded dengan warna purple saat fokus.
  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.montserrat(fontSize: 12, color: _C.gray),
    filled: true,
    fillColor: _C.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _C.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _C.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _C.purple),
    ),
  );

  /// Membangun widget dropdown yang sudah distilisasi sesuai tema aplikasi.
  /// Mendukung tipe generik [T] dan dapat dinonaktifkan dengan [onChanged] null.
  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _C.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(
            hint,
            style: GoogleFonts.montserrat(fontSize: 12, color: _C.gray),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: _C.purple,
            size: 18,
          ),
          style: GoogleFonts.montserrat(fontSize: 12, color: _C.charcoal),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// Membangun banner informasi yang muncul ketika kota yang dipilih
  /// di luar area Jabodetabek, menjelaskan bahwa kurir Puspita tidak tersedia.
  Widget _buildInfoBanner() => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: _C.rose,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _C.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 16, color: _C.purple),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Kurir Puspita hanya tersedia untuk area Jabodetabek. Silakan gunakan kurir di bawah.',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: _C.purple,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );

  /// Membangun seksi khusus kurir Puspita Florist yang hanya tampil
  /// untuk area Jabodetabek, dengan layanan "Antar Langsung" same day
  /// dan biaya tetap Rp 200.000.
  Widget _buildPuspitaSection() {
    const puspitaKey = 'puspita-Antar Langsung';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kurir Puspita Florist (Jabodetabek)',
          style: GoogleFonts.libreBaskerville(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _C.charcoal,
          ),
        ),
        const SizedBox(height: 12),
        _ShippingOptionCard(
          service: 'Antar Langsung',
          cost: 200000,
          etd: 'Same Day',
          totalBerat: widget.totalBerat,
          totalHarga: widget.totalHarga,
          isSelected: _selectedKey == puspitaKey,
          accentColor: _C.gold,
          rupiah: _rupiah,
          onPilih: () => _pilihDanLanjut(
            key: puspitaKey,
            courierName: 'Puspita',
            service: 'Antar Langsung',
            etd: 'Same Day',
            biaya: 200000,
          ),
        ),
      ],
    );
  }

  /// Membangun daftar kartu opsi pengiriman hasil cek ongkir
  /// berdasarkan kurir dan layanan yang tersedia.
  Widget _buildCostResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hasil Cek Ongkir',
          style: GoogleFonts.libreBaskerville(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _C.charcoal,
          ),
        ),
        const SizedBox(height: 12),
        ..._costs.map((c) {
          final key = '$_selectedCourier-${c.service}';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShippingOptionCard(
              service: '$_selectedCourier ${c.service}',
              cost: c.cost,
              etd: c.etd,
              totalBerat: widget.totalBerat,
              totalHarga: widget.totalHarga,
              isSelected: _selectedKey == key,
              accentColor: _C.purple,
              rupiah: _rupiah,
              onPilih: () => _pilihDanLanjut(
                key: key,
                courierName: _selectedCourier!,
                service: c.service,
                etd: c.etd,
                biaya: c.cost,
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─── Kartu opsi pengiriman ─────────────────────────────────────────────
/// Widget kartu yang menampilkan satu opsi layanan pengiriman beserta
/// biaya, estimasi, berat total, dan total harga. Mendukung state terpilih
/// dengan visual highlight pada border dan badge "TERPILIH".
class _ShippingOptionCard extends StatelessWidget {
  final String service;
  final int cost;
  final String etd;
  final int totalBerat;
  final int totalHarga;
  final bool isSelected;
  final Color accentColor;
  final String Function(int) rupiah;
  final VoidCallback onPilih;

  const _ShippingOptionCard({
    required this.service,
    required this.cost,
    required this.etd,
    required this.totalBerat,
    required this.totalHarga,
    required this.isSelected,
    required this.accentColor,
    required this.rupiah,
    required this.onPilih,
  });

  /// Membangun tampilan kartu opsi pengiriman dengan nama layanan di atas,
  /// informasi biaya/estimasi/berat/total dalam Wrap, dan tombol "PILIH" di bawah.
  /// Border menjadi lebih tebal dan berwarna saat kartu dalam keadaan terpilih.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? accentColor : _C.border,
          width: isSelected ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service,
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
              // Badge "TERPILIH" hanya muncul saat kartu dipilih
              if (isSelected)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    'TERPILIH',
                    style: GoogleFonts.montserrat(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: _C.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _miniInfo('Biaya', 'Rp ${rupiah(cost)}'),
              // Badge pill untuk estimasi waktu pengiriman
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: _C.rose,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: _C.border),
                ),
                child: Text(
                  etd,
                  style: GoogleFonts.montserrat(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _C.purple,
                  ),
                ),
              ),
              _miniInfo('Total Berat', '$totalBerat Gram'),
              _miniInfo('Total Harga', 'Rp ${rupiah(totalHarga)}'),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onPilih,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  // Label tombol berubah saat sudah terpilih
                  isSelected ? 'TERPILIH ✓' : 'PILIH  →',
                  style: GoogleFonts.montserrat(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: _C.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Membangun widget info kecil dua baris: label abu-abu di atas
  /// dan nilai tebal di bawah. Digunakan untuk menampilkan biaya, berat, dll.
  Widget _miniInfo(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: GoogleFonts.montserrat(fontSize: 9, color: _C.gray)),
      Text(
        value,
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _C.charcoal,
        ),
      ),
    ],
  );
}

// ─── Contoh penggunaan di main.dart ──────────────────────────────────
/*
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(fontFamily: 'Montserrat'),
      home: ShippingPage(
        totalHarga: 350000,
        totalBerat: 1200,
        orderItems: const [
          OrderItem(
            nama: 'Buket Mawar Merah',
            foto: 'buket_merah.jpg',
            harga: 250000,
            quantity: 1,
            berat: 800,
          ),
          OrderItem(
            nama: 'Lily Putih',
            foto: 'lily_putih.jpg',
            harga: 100000,
            quantity: 1,
            berat: 400,
          ),
        ],
      ),
    );
  }
}
*/
