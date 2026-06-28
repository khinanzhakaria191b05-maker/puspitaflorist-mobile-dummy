import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- Sudah ditambahkan
import '../beranda/home_page.dart';

// ─── Color Palette ────────────────────────────────────────────────
class AppColors {
  static const deepPlum = Color(0xFF3B1C32);
  static const roseMedium = Color(0xFF6A1E55);
  static const roseAccent = Color(0xFFA64D79);
  static const rosePale = Color(0xFFF5E8F0);
  static const roseLight = Color(0xFFFCFAFB);
  static const border = Color(0xFFF1E9ED);
  static const textMuted = Color(0xFF8E8E93);
  static const white = Color(0xFFFFFFFF);
  static const background = Color(0xFFFDFBFC);
}

// ─── Login Page ───────────────────────────────────────────────────
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePass = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // Fungsi diubah menjadi async untuk membaca SharedPreferences
  void _onMasuk() async {
    final emailInput = _emailCtrl.text.trim();
    final passwordInput = _passwordCtrl.text.trim();

    // 1. Validasi jika belum diisi (Kalo kosong gabisa masuk)
    if (emailInput.isEmpty || passwordInput.isEmpty) {
      _showErrorSnackBar('Email dan Password wajib diisi!');
      return;
    }

    // 2. Ambil data email & password yang disimpan dari Halaman Registrasi
    final prefs = await SharedPreferences.getInstance();
    
    // Jika user belum pernah registrasi, default-nya menggunakan akun ini:
    final registeredEmail = prefs.getString('saved_email') ?? 'admin@puspitaaflorist.com';
    final registeredPassword = prefs.getString('saved_password') ?? 'password123';

    // 3. Validasi kredensial (Mencocokkan dengan data registrasi)
    if (emailInput != registeredEmail || passwordInput != registeredPassword) {
      _showErrorSnackBar('Email atau Password salah!');
      return;
    }

    // 4. Jika benar, masuk ke HomePage
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    }
  }

  // Fungsi pembantu untuk memunculkan pesan peringatan merah melayang
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            color: AppColors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _onLupaPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Fitur lupa password belum tersedia.',
          style: GoogleFonts.inter(color: AppColors.white),
        ),
        backgroundColor: AppColors.roseAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.8, -0.8),
            radius: 1.5,
            colors: [AppColors.background, AppColors.rosePale],
          ),
        ),
        child: Center(
          child: isWide ? _buildWideLayout() : _buildNarrowLayout(),
        ),
      ),
    );
  }

  Widget _buildWideLayout() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 620),
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6D2DC)),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPlum.withValues(alpha: .09),
            blurRadius: 80,
            offset: const Offset(0, 30),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Row(
          children: [
            Expanded(flex: 13, child: _buildImagePanel()),
            Expanded(flex: 10, child: _buildFormPanel()),
          ],
        ),
      ),
    );
  }

  Widget _buildNarrowLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: _buildFormPanel(),
    );
  }

  Widget _buildImagePanel() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'assets/images/login_admin.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: AppColors.deepPlum),
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xD93B1C32)],
            ),
          ),
        ),
        Positioned(
          bottom: 52,
          left: 48,
          right: 48,
          child: Text(
            '"Elegance in every petal,\nprecision in every order."',
            style: GoogleFonts.playfairDisplay(
              color: AppColors.white,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormPanel() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.roseAccent.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.roseAccent.withValues(alpha: .18)),
            ),
            child: Text(
              'PORTAL MANAGEMENT',
              style: GoogleFonts.inter(
                color: AppColors.roseAccent,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text(
            'Puspitaa Florist',
            style: GoogleFonts.playfairDisplay(
              color: AppColors.deepPlum,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Masuk ke panel admin dengan akun yang valid.',
            style: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 40),

          // Email
          _fieldLabel('EMAIL'),
          const SizedBox(height: 8),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.inter(color: AppColors.deepPlum, fontSize: 15),
            decoration: _inputDeco(
              hint: 'admin@puspitaaflorist.com',
              icon: Icons.mail_outline_rounded,
            ),
          ),
          const SizedBox(height: 20),

          // Password
          _fieldLabel('PASSWORD'),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePass,
            style: GoogleFonts.inter(color: AppColors.deepPlum, fontSize: 15),
            decoration:
                _inputDeco(
                  hint: '••••••••',
                  icon: Icons.lock_outline_rounded,
                ).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePass
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
          ),
          const SizedBox(height: 28),

          // Tombol Masuk
          GestureDetector(
            onTap: _onMasuk,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.deepPlum, AppColors.roseMedium],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepPlum.withValues(alpha: .25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'MASUK',
                  style: GoogleFonts.inter(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Lupa Password
          Center(
            child: GestureDetector(
              onTap: _onLupaPassword,
              child: Text(
                'Lupa password?',
                style: GoogleFonts.inter(
                  color: AppColors.roseAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        color: AppColors.deepPlum,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }

  InputDecoration _inputDeco({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        color: AppColors.textMuted.withValues(alpha: .6),
        fontSize: 14,
      ),
      prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
      filled: true,
      fillColor: AppColors.roseLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.roseAccent, width: 1.8),
      ),
    );
  }
}