import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../kategori/kategori_page.dart';
import '../product/product_page.dart';
import '../v_order/cart_page.dart';

// ─── Warna ────────────────────────────────────────────────────────
class C {
  static const purple = Color(0xFF6A1E55);
  static const gold = Color(0xFFA64D79);
  static const dark = Color(0xFF3B1C32);
  static const lightBg = Color(0xFFFAF5F8);
  static const sectionRose = Color(0xFFF7F0F4);
  static const textGray = Color(0xFF7D6E77);
  static const white = Color(0xFFFFFFFF);
  static const border = Color(0xFFF1E9ED);
}

// ─── Data Dummy ────────────────────────────────────────────────────
final List<Map<String, String>> heroSlides = [
  {
    'sub': 'Premium Floral Artistry',
    'title': 'Bouquet',
    'img': 'assets/images/gambar1.jpg',
  },
  {
    'sub': 'Elegan & Berkesan',
    'title': 'Glass Bag',
    'img': 'assets/images/gambar2.jpg',
  },
  {
    'sub': 'Untuk Momen Istimewa',
    'title': 'Standing Flower',
    'img': 'assets/images/gambar3.jpg',
  },
  {
    'sub': 'Dekorasi Premium',
    'title': 'Event Decoration',
    'img': 'assets/images/gambar4.jpg',
  },
];

final List<String> kategoriDummy = [
  'Hand Bouquet',
  'Flower Box',
  'Standing Flower',
  'Glass Bag',
  'Event Decoration',
  'Bunga Papan',
];

// ─── HomePage ─────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _heroIndex = 0;
  final PageController _pageCtrl = PageController();

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  // status toko berdasarkan jam
  Map<String, dynamic> get _storeStatus {
    final h = DateTime.now().hour;
    final open = h >= 7 && h < 21;
    return {
      'open': open,
      'label': open ? '🟢 Buka' : '🔴 Tutup',
      'color': open ? const Color(0xFF2e7d32) : const Color(0xFFc62828),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.white,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildHeroSlider()),
          SliverToBoxAdapter(child: _buildKategoriSection()),
          SliverToBoxAdapter(child: _buildProdukSection()),
          SliverToBoxAdapter(child: _buildAboutSection()),
          SliverToBoxAdapter(child: _buildContactSection()),
          SliverToBoxAdapter(child: _buildFooter()),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────
  SliverAppBar _buildAppBar() {
    final status = _storeStatus;
    return SliverAppBar(
      pinned: true,
      backgroundColor: C.white,
      elevation: 0,
      shadowColor: C.purple.withValues(alpha: .07),
      scrolledUnderElevation: 4,
      toolbarHeight: 70,
      title: Row(
        children: [
          // Status toko
          Container(
            padding: const EdgeInsets.only(left: 10),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: C.purple, width: 2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'STATUS TOKO',
                  style: GoogleFonts.montserrat(
                    fontSize: 8,
                    letterSpacing: 2,
                    color: C.textGray,
                  ),
                ),
                Text(
                  status['label'],
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: status['color'],
                  ),
                ),
              ],
            ),
          ),
          // Brand
          Expanded(
            child: Center(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 18,
                    letterSpacing: 5,
                    color: C.dark,
                  ),
                  children: const [
                    TextSpan(text: 'PUSPITA FLORIST'),
                    TextSpan(
                      text: '.',
                      style: TextStyle(
                        color: C.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Ikon keranjang
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: C.dark),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            ),
          ),
          // Ikon user
          IconButton(
            icon: const Icon(Icons.person_outline, color: C.dark),
            onPressed: () {},
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(46),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: C.border)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: Row(
              children: [
                _navItem('Beranda'),
                _navItem(
                  'Kategori',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const KategoriPage()),
                  ),
                ),
                _navItem(
                  'Produk',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProdukPage()),
                  ),
                ),
                _navItem('Tentang'),
                _navItem('Kontak'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14),
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.montserrat(
            fontSize: 10,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w500,
            color: C.textGray,
          ),
        ),
      ),
    );
  }

  // ── Hero Slider ────────────────────────────────────────────────
  Widget _buildHeroSlider() {
    return SizedBox(
      height: 340,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageCtrl,
            itemCount: heroSlides.length,
            onPageChanged: (i) => setState(() => _heroIndex = i),
            itemBuilder: (_, i) {
              final s = heroSlides[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    s['img']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: C.dark),
                  ),
                  Container(color: C.dark.withValues(alpha: .35)),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s['sub']!,
                          style: GoogleFonts.montserrat(
                            color: C.white,
                            fontSize: 10,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s['title']!,
                          style: GoogleFonts.libreBaskerville(
                            color: C.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProdukPage(),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: C.gold,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'LIHAT PRODUK',
                              style: GoogleFonts.montserrat(
                                color: C.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          // Arrow kiri
          Positioned(
            left: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: () => _pageCtrl.previousPage(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.ease,
                ),
                child: _arrowBtn(Icons.chevron_left),
              ),
            ),
          ),
          // Arrow kanan
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: () => _pageCtrl.nextPage(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.ease,
                ),
                child: _arrowBtn(Icons.chevron_right),
              ),
            ),
          ),
          // Dots
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                heroSlides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _heroIndex == i ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _heroIndex == i
                        ? C.gold
                        : C.white.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowBtn(IconData icon) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: C.dark.withValues(alpha: .4),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: C.white, size: 20),
  );

  // ── Kategori Section ───────────────────────────────────────────
  Widget _buildKategoriSection() {
    return Container(
      color: C.lightBg,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        children: [
          _sectionHeading('KATEGORI'),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
            ),
            itemCount: kategoriDummy.length,
            itemBuilder: (_, i) => _KategoriCard(
              number: '${(i + 1).toString().padLeft(2, '0')}',
              name: kategoriDummy[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KategoriPage()),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KategoriPage()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: C.purple, width: 1.5),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  'SEMUA KATEGORI  →',
                  style: GoogleFonts.montserrat(
                    color: C.purple,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Produk Section ─────────────────────────────────────────────
  Widget _buildProdukSection() {
    final produkDummy = [
      {
        'nama': 'Bouquet Mawar Merah',
        'harga': 'Rp 150.000',
        'img': 'assets/images/img-produk/1.jpg',
      },
      {
        'nama': 'Glass Bag Peony',
        'harga': 'Rp 200.000',
        'img': 'assets/images/img-produk/2.jpg',
      },
      {
        'nama': 'Standing Flower Pink',
        'harga': 'Rp 350.000',
        'img': 'assets/images/img-produk/3.jpg',
      },
      {
        'nama': 'Flower Box Pastel',
        'harga': 'Rp 280.000',
        'img': 'assets/images/img-produk/4.jpg',
      },
      {
        'nama': 'Buket Wisuda Elegance',
        'harga': 'Rp 175.000',
        'img': 'assets/images/img-produk/5.jpg',
      },
      {
        'nama': 'Event Decoration Set',
        'harga': 'Rp 1.500.000',
        'img': 'assets/images/img-produk/6.jpg',
      },
    ];

    return Container(
      color: C.white,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        children: [
          _sectionHeading('PRODUK KAMI'),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: produkDummy.length,
            itemBuilder: (_, i) => _ProdukCard(produk: produkDummy[i]),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProdukPage()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: C.purple, width: 1.5),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                'SEMUA PRODUK  →',
                style: GoogleFonts.montserrat(
                  color: C.purple,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── About Section ──────────────────────────────────────────────
  Widget _buildAboutSection() {
    return Container(
      color: C.sectionRose,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/login_admin.jpg',
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(height: 220, color: C.purple),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'PUSPITAA FLORIST',
            style: GoogleFonts.libreBaskerville(
              fontSize: 22,
              letterSpacing: 2,
              color: C.dark,
            ),
          ),
          const SizedBox(height: 4),
          Container(width: 50, height: 2, color: C.gold),
          const SizedBox(height: 20),
          Text(
            'Puspitaa Florist adalah butik bunga premium di Bekasi yang berdedikasi untuk menciptakan rangkaian bunga artistik yang menangkap emosi terdalam di setiap momen spesial Anda.',
            style: GoogleFonts.montserrat(
              color: C.textGray,
              fontSize: 13,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Kami mengkurasi bunga segar terbaik setiap harinya untuk memastikan setiap Hand Bouquet, Flower Box, dan Standing Flower yang kami kirimkan membawa kebahagiaan sempurna.',
            style: GoogleFonts.montserrat(
              color: C.textGray,
              fontSize: 13,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: C.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: C.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HUBUNGI KAMI',
                  style: GoogleFonts.montserrat(
                    color: C.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _waButton(
                        'Consul Wedding\nBouquet & Co',
                        '6282246707294',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _waButton(
                        'Info Kelas &\nKerjasama',
                        '6285280305564',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _waButton(String label, String number) {
    return GestureDetector(
      onTap: () => launchUrl(Uri.parse('https://wa.me/$number')),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: C.white,
          border: Border.all(color: C.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.chat, color: Color(0xFF25D366), size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: C.dark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Contact Section ────────────────────────────────────────────
  Widget _buildContactSection() {
    return Container(
      color: C.white,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kunjungi Lokasi Kami',
            style: GoogleFonts.libreBaskerville(fontSize: 24, color: C.purple),
          ),
          const SizedBox(height: 4),
          Text(
            'PREMIUM FLORAL ARTISTRY IN BEKASI',
            style: GoogleFonts.montserrat(
              color: C.gold,
              fontSize: 9,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          _contactItem(
            Icons.location_on_outlined,
            'Prima Orchard Trade Mall\nRT.001/RW.012, Harapan Baru, Kec. Bekasi Utara\nKota Bekasi, Jawa Barat 17123',
          ),
          const SizedBox(height: 16),
          _contactItem(
            Icons.phone_outlined,
            'WA/Phone: 0813-2497-7359\nInstagram: @puspitaaflorist',
          ),
          const SizedBox(height: 24),
          // Placeholder peta
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 200,
              color: C.lightBg,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.map_outlined, size: 48, color: C.purple),
                    const SizedBox(height: 8),
                    Text(
                      'Peta Lokasi',
                      style: GoogleFonts.montserrat(
                        color: C.textGray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => launchUrl(
              Uri.parse('https://maps.app.goo.gl/UfmAcEnKPtp7mLiV8'),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: C.purple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'GET DIRECTIONS',
                  style: GoogleFonts.montserrat(
                    color: C.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: C.purple, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.montserrat(
              color: C.textGray,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }

  // ── Footer ─────────────────────────────────────────────────────
  Widget _buildFooter() {
    return Container(
      color: C.dark,
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: GoogleFonts.libreBaskerville(
                fontSize: 20,
                letterSpacing: 4,
                color: C.white,
              ),
              children: const [
                TextSpan(text: 'PUSPITA FLORIST'),
                TextSpan(
                  text: '.',
                  style: TextStyle(color: C.gold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Menghadirkan keindahan alam ke dalam ruang Anda. Kami percaya bahwa setiap bunga memiliki cerita.',
            style: GoogleFonts.montserrat(
              color: const Color(0xFFBBBBBB),
              fontSize: 12,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 20),
          // Sosial media
          Row(
            children: [
              _socialBtn(
                Icons.camera_alt_outlined,
                'https://www.instagram.com/puspitaaflorist',
              ),
              const SizedBox(width: 10),
              _socialBtn(
                Icons.chat_bubble_outline,
                'https://wa.me/6281324977359',
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Divider(color: Color(0xFF4A3040)),
          const SizedBox(height: 14),
          Text(
            '© 2026 Puspitaa Florist. All Rights Reserved.',
            style: GoogleFonts.montserrat(
              color: const Color(0xFF7D6E77),
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Handcrafted with ❤ in Bekasi',
            style: GoogleFonts.montserrat(
              color: const Color(0xFF555555),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialBtn(IconData icon, String url) {
    return GestureDetector(
      onTap: () => launchUrl(Uri.parse(url)),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: C.white.withValues(alpha: .05),
          shape: BoxShape.circle,
          border: Border.all(color: C.white.withValues(alpha: .1)),
        ),
        child: Icon(icon, color: C.white, size: 16),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────
  Widget _sectionHeading(String title) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.libreBaskerville(
            fontSize: 26,
            letterSpacing: 3,
            color: C.dark,
          ),
        ),
        const SizedBox(height: 12),
        Container(width: 50, height: 2, color: C.gold),
      ],
    );
  }
}

// ─── Kategori Card Widget ──────────────────────────────────────────
class _KategoriCard extends StatefulWidget {
  final String number, name;
  final VoidCallback onTap;
  const _KategoriCard({
    required this.number,
    required this.name,
    required this.onTap,
  });
  @override
  State<_KategoriCard> createState() => _KategoriCardState();
}

class _KategoriCardState extends State<_KategoriCard> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _hovered = true),
      onTapUp: (_) => setState(() => _hovered = false),
      onTapCancel: () => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered ? C.gold : const Color(0xFFDFC8D8),
            width: 1,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: C.purple.withValues(alpha: .1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.number,
              style: GoogleFonts.libreBaskerville(
                fontSize: 36,
                color: _hovered
                    ? const Color(0xFFDDB0CC)
                    : const Color(0xFFF0E0EA),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.name,
              style: GoogleFonts.libreBaskerville(
                fontSize: 13,
                color: _hovered ? C.purple : C.dark,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDFC8D8)),
                    color: _hovered ? C.purple : Colors.transparent,
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 12,
                    color: _hovered ? C.white : C.gold,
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

// ─── Produk Card Widget ────────────────────────────────────────────
class _ProdukCard extends StatelessWidget {
  final Map<String, String> produk;
  const _ProdukCard({required this.produk});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Image.asset(
                produk['img']!,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: C.lightBg),
              ),
            ),
          ),
          // Info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produk['nama']!,
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 13,
                    color: C.dark,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  produk['harga']!,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: C.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${produk['nama']} ditambahkan!',
                          style: GoogleFonts.montserrat(color: C.white),
                        ),
                        backgroundColor: C.dark,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: const EdgeInsets.all(16),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: C.purple,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Center(
                        child: Text(
                          'PESAN',
                          style: GoogleFonts.montserrat(
                            color: C.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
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
