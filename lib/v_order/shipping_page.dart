import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'payment_page.dart'; // pastikan baris ini ada di atas
import 'order_model.dart';

// ─── Warna ────────────────────────────────────────────────────────
class _C {
  static const purple = Color(0xFF6A1E55);
  static const dark = Color(0xFF3B1C32);
  static const charcoal = Color(0xFF2C2C2A);
  static const white = Color(0xFFFFFFFF);
  static const rose = Color(0xFFFDF6FA);
  static const border = Color(0xFFF1E9ED);
  static const gray = Color(0xFF9CA3AF);
  static const gold = Color(0xFFA64D79);
}

class ShippingCost {
  final String service;
  final int cost;
  final String etd;
  ShippingCost({required this.service, required this.cost, required this.etd});
}

class ShippingPage extends StatefulWidget {
  final int totalHarga;
  final int totalBerat;
  final List<OrderItem> orderItems; // diteruskan ke PaymentPage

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
  // ── Data dummy provinsi & kota ─────────────────────────────────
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

  static const Set<String> _jabodetabekCityIds = {
    '151', '152', '153', '154', '155', // Jakarta
    '55', // Bekasi
    '17', // Bogor
    '63', // Depok
    '457', '458', // Tangerang & Tangsel
  };

  final List<String> _couriers = const ['JNE', 'POS', 'TIKI'];

  String? _selectedProvince;
  String? _selectedCityId;
  String? _selectedCourier;
  final _kodePosCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();

  List<ShippingCost> _costs = [];
  bool _hasSearched = false;
  String? _selectedKey;

  @override
  void dispose() {
    _kodePosCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  bool get _isPuspitaAvailable =>
      _selectedCityId != null && _jabodetabekCityIds.contains(_selectedCityId);

  List<Map<String, String>> get _cityOptions =>
      _citiesByProvince[_selectedProvince] ?? [];

  // ── Cek ongkir ────────────────────────────────────────────────
  void _cekOngkir() {
    if (_selectedProvince == null ||
        _selectedCityId == null ||
        _selectedCourier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        _snackBar('Lengkapi provinsi, kota, dan kurir terlebih dahulu'),
      );
      return;
    }
    setState(() {
      _hasSearched = true;
      _selectedKey = null;
      _costs = _dummyCostsFor(_selectedCourier!);
    });
  }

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

  // ── Pilih pengiriman → navigasi ke PaymentPage ─────────────────
  void _pilihPengiriman({
    required String key,
    required String kurirName,
    required String service,
    required String etd,
    required int biaya,
  }) {
    setState(() => _selectedKey = key);

    final order = Order(
      items: widget.orderItems,
      biayaOngkir: biaya,
      kurir: kurirName,
      layananOngkir: service,
      estimasiOngkir: etd,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentPage(order: order)),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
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

  SnackBar _snackBar(String msg) => SnackBar(
    content: Text(msg, style: GoogleFonts.montserrat(color: _C.white)),
    backgroundColor: _C.dark,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(16),
  );

  // ── Build ─────────────────────────────────────────────────────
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
              _selectedCityId = null;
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

  Widget _buildInfoBanner() {
    return Container(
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
  }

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
          onPilih: () => _pilihPengiriman(
            key: puspitaKey,
            kurirName: 'Puspita',
            service: 'Antar Langsung',
            etd: 'Same Day',
            biaya: 200000,
          ),
        ),
      ],
    );
  }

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
          final optionKey = '$_selectedCourier-${c.service}';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShippingOptionCard(
              service: '$_selectedCourier ${c.service}',
              cost: c.cost,
              etd: c.etd,
              totalBerat: widget.totalBerat,
              totalHarga: widget.totalHarga,
              isSelected: _selectedKey == optionKey,
              accentColor: _C.purple,
              rupiah: _rupiah,
              onPilih: () => _pilihPengiriman(
                key: optionKey,
                kurirName: _selectedCourier!,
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

// ─── Kartu opsi pengiriman ─────────────────────────────────────────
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
