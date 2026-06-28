import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../product/product_page.dart';
import '../v_order/shipping_page.dart';
import '../v_order/order_model.dart';

// ─── Warna ───────────────────────────────────────────────────────────
/// Kelas konstanta warna yang digunakan secara konsisten di seluruh halaman keranjang.
class _C {
  static const purple = Color(0xFF6A1E55);
  static const dark = Color(0xFF3B1C32);
  static const charcoal = Color(0xFF2C2C2A);
  static const white = Color(0xFFFFFFFF);
  static const rose = Color(0xFFFDF6FA);
  static const border = Color(0xFFF1E9ED);
  static const gray = Color(0xFF9CA3AF);
}

// ─── Model dummy item keranjang ──────────────────────────────────────
/// Model data untuk satu item di dalam keranjang belanja.
/// [quantity] bersifat mutable karena dapat diubah oleh pengguna.
class CartItem {
  final int id;
  final String namaProduk;
  final String kategori;
  final String imageUrl;
  final int berat;
  final int stok;
  final int harga;
  int quantity;

  CartItem({
    required this.id,
    required this.namaProduk,
    required this.kategori,
    required this.imageUrl,
    required this.berat,
    required this.stok,
    required this.harga,
    this.quantity = 1,
  });
}

/// Halaman keranjang belanja yang menampilkan daftar item,
/// total harga & berat, serta tombol untuk lanjut ke pengiriman.
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  /// Daftar item dummy yang mensimulasikan isi keranjang belanja pengguna.
  final List<CartItem> _items = [
    CartItem(
      id: 1,
      namaProduk: 'Bouquet Mawar Merah',
      kategori: 'Hand Bouquet',
      imageUrl: 'assets/images/img-produk/1.jpg',
      berat: 350,
      stok: 12,
      harga: 150000,
      quantity: 1,
    ),
    CartItem(
      id: 2,
      namaProduk: 'Glass Bag Peony',
      kategori: 'Glass Bag',
      imageUrl: 'assets/images/img-produk/2.jpg',
      berat: 500,
      stok: 8,
      harga: 200000,
      quantity: 2,
    ),
    CartItem(
      id: 3,
      namaProduk: 'Standing Flower Pink',
      kategori: 'Standing Flower',
      imageUrl: 'assets/images/img-produk/3.jpg',
      berat: 1800,
      stok: 4,
      harga: 350000,
      quantity: 1,
    ),
  ];

  /// Map untuk menyimpan TextEditingController per item berdasarkan ID-nya.
  /// Digunakan agar setiap field quantity memiliki controller tersendiri.
  final Map<int, TextEditingController> _qtyControllers = {};

  /// Mengembalikan TextEditingController untuk item tertentu.
  /// Jika belum ada, buat controller baru dengan nilai quantity saat ini,
  /// lalu simpan ke dalam map agar tidak dibuat ulang setiap build.
  TextEditingController _controllerFor(CartItem item) {
    return _qtyControllers.putIfAbsent(
      item.id,
      () => TextEditingController(text: item.quantity.toString()),
    );
  }

  /// Membersihkan semua TextEditingController saat widget dihapus dari tree
  /// untuk mencegah memory leak.
  @override
  void dispose() {
    for (final c in _qtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Getter untuk menghitung total harga semua item dalam keranjang
  /// (harga satuan × quantity untuk setiap item).
  int get _totalHarga =>
      _items.fold(0, (sum, item) => sum + item.harga * item.quantity);

  /// Getter untuk menghitung total berat semua item dalam keranjang
  /// (berat satuan × quantity untuk setiap item), dalam satuan Gram.
  int get _totalBerat =>
      _items.fold(0, (sum, item) => sum + item.berat * item.quantity);

  /// Getter yang mengonversi daftar [CartItem] menjadi daftar [OrderItem]
  /// sesuai format yang dibutuhkan oleh ShippingPage dan PaymentPage.
  List<OrderItem> get _orderItems => _items
      .map(
        (e) => OrderItem(
          nama: e.namaProduk,
          foto: e.imageUrl,
          harga: e.harga,
          quantity: e.quantity,
          berat: e.berat,
        ),
      )
      .toList();

  /// Mengonversi nilai integer ke format Rupiah dengan pemisah titik.
  /// Contoh: 200000 → "200.000"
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

  /// Memvalidasi dan menerapkan perubahan quantity dari field input.
  /// Jika nilai tidak valid (bukan angka atau kurang dari 1), kembalikan
  /// nilai sebelumnya dan tampilkan pesan error via SnackBar.
  void _updateQuantity(CartItem item) {
    final controller = _controllerFor(item);
    final value = int.tryParse(controller.text);
    if (value == null || value < 1) {
      controller.text = item.quantity.toString(); // Reset ke nilai sebelumnya
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(_snackBar('Quantity tidak valid'));
      return;
    }
    setState(() => item.quantity = value);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(_snackBar('${item.namaProduk} diperbarui'));
  }

  /// Menghapus item dari keranjang berdasarkan ID-nya, sekaligus
  /// membuang controller quantity-nya untuk mencegah memory leak.
  void _removeItem(CartItem item) {
    setState(() {
      _items.removeWhere((e) => e.id == item.id);
      _qtyControllers.remove(item.id)?.dispose();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(_snackBar('${item.namaProduk} dihapus dari keranjang'));
  }

  /// Membuat objek SnackBar dengan gaya yang konsisten (floating, rounded).
  /// Digunakan untuk notifikasi update quantity, hapus item, dan error.
  SnackBar _snackBar(String msg) => SnackBar(
    content: Text(msg, style: GoogleFonts.montserrat(color: _C.white)),
    backgroundColor: _C.dark,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(16),
  );

  /// Membangun tampilan utama halaman dengan AppBar bergaris dekoratif.
  /// Jika keranjang kosong tampilkan empty state, jika ada item tampilkan konten.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.white,
      appBar: AppBar(
        backgroundColor: _C.white,
        elevation: 0,
        foregroundColor: _C.charcoal,
        centerTitle: true,
        title: Text(
          'Keranjang Belanja',
          style: GoogleFonts.libreBaskerville(
            fontSize: 18,
            letterSpacing: 1.5,
            color: _C.charcoal,
          ),
        ),
        // Garis dekoratif tipis di bawah judul AppBar
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Center(
              child: Container(width: 60, height: 3, color: _C.purple),
            ),
          ),
        ),
      ),
      body: _items.isEmpty ? _buildEmptyCart() : _buildCartContent(),
    );
  }

  /// Membangun tampilan empty state saat keranjang tidak berisi item.
  /// Menampilkan ikon belanja, pesan, dan tombol navigasi ke halaman produk.
  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon keranjang dalam lingkaran dekoratif
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _C.rose,
                shape: BoxShape.circle,
                border: Border.all(color: _C.border),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 40,
                color: _C.purple,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Keranjang belanja kosong.',
              style: GoogleFonts.montserrat(color: _C.gray, fontSize: 13),
            ),
            const SizedBox(height: 20),
            // Tombol navigasi ke halaman produk
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProdukPage()),
              ),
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
                  'BELANJA SEKARANG',
                  style: GoogleFonts.montserrat(
                    color: _C.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Membangun tampilan utama keranjang saat ada item di dalamnya.
  /// Terdiri dari ListView daftar kartu item (scrollable) dan footer ringkasan.
  Widget _buildCartContent() {
    return Column(
      children: [
        // Daftar kartu item yang dapat di-scroll
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _CartItemCard(
              item: _items[i],
              controller: _controllerFor(_items[i]),
              rupiah: _rupiah,
              onUpdate: () => _updateQuantity(_items[i]),
              onRemove: () => _removeItem(_items[i]),
            ),
          ),
        ),
        // Footer ringkasan total dan tombol checkout
        _buildFooter(),
      ],
    );
  }

  /// Membangun footer yang menampilkan total berat, total harga,
  /// dan tombol "PILIH PENGIRIMAN" untuk lanjut ke ShippingPage.
  /// Menggunakan SafeArea agar tidak tertutup navigation bar di iOS/Android.
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: BoxDecoration(
        color: _C.rose,
        border: Border(top: BorderSide(color: _C.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Baris total berat
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Berat',
                  style: GoogleFonts.montserrat(fontSize: 12, color: _C.gray),
                ),
                Text(
                  '$_totalBerat Gram',
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _C.charcoal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Baris total harga
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Harga',
                  style: GoogleFonts.montserrat(fontSize: 12, color: _C.gray),
                ),
                Text(
                  'Rp ${_rupiah(_totalHarga)}',
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _C.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Tombol checkout — navigasi ke ShippingPage dengan data pesanan
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShippingPage(
                    totalHarga: _totalHarga,
                    totalBerat: _totalBerat,
                    orderItems: _orderItems,
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: _C.purple,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: _C.purple.withValues(alpha: .2),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'PILIH PENGIRIMAN  →',
                    style: GoogleFonts.montserrat(
                      color: _C.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Kartu item keranjang ─────────────────────────────────────────
/// Widget kartu untuk menampilkan satu item dalam keranjang belanja.
/// Menampilkan foto produk, nama, kategori, berat, stok, harga satuan,
/// field quantity yang dapat diedit, tombol update, dan total per item.
class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final TextEditingController controller;
  final String Function(int) rupiah;
  final VoidCallback onUpdate;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.controller,
    required this.rupiah,
    required this.onUpdate,
    required this.onRemove,
  });

  /// Membangun tampilan kartu item dengan dua bagian utama:
  /// 1. Baris atas: foto produk + info (nama, kategori, berat, stok) + tombol hapus
  /// 2. Baris bawah: harga satuan + field quantity + tombol UPDATE + total item
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Bagian 1: Info produk ──────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto produk dengan fallback warna rose jika gambar gagal dimuat
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  item.imageUrl,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(width: 64, height: 64, color: _C.rose),
                ),
              ),
              const SizedBox(width: 12),
              // Nama produk, badge kategori, dan info berat/stok
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge kategori berbentuk pill berwarna purple
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _C.purple,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        item.kategori.toUpperCase(),
                        style: GoogleFonts.montserrat(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: _C.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.namaProduk,
                      style: GoogleFonts.libreBaskerville(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _C.charcoal,
                      ),
                    ),
                    const SizedBox(height: 3),
                    // Info berat dan stok tersisa dalam satu baris
                    Text(
                      'Berat: ${item.berat} Gram  •  Stok: ${item.stok}',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: _C.gray,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol hapus item (ikon X dalam lingkaran)
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _C.rose,
                    shape: BoxShape.circle,
                    border: Border.all(color: _C.border),
                  ),
                  child: const Icon(Icons.close, size: 15, color: _C.purple),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          // Garis pemisah antara info produk dan kontrol quantity
          const Divider(height: 1, color: _C.border),
          const SizedBox(height: 12),

          // ── Bagian 2: Harga + kontrol quantity ────────────────
          Row(
            children: [
              // Kolom harga satuan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Harga',
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        color: _C.gray,
                      ),
                    ),
                    Text(
                      'Rp ${rupiah(item.harga)}',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _C.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
              // Field input quantity (hanya angka, lebar tetap 50)
              SizedBox(
                width: 50,
                height: 34,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    color: _C.charcoal,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: _C.rose,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _C.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _C.purple),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _C.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Tombol UPDATE untuk menerapkan perubahan quantity
              GestureDetector(
                onTap: onUpdate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: _C.purple,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    'UPDATE',
                    style: GoogleFonts.montserrat(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: _C.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          // Total harga per item (harga × quantity), rata kanan
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total: Rp ${rupiah(item.harga * item.quantity)}',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _C.purple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
