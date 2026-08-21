import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _shakeController;
  late AnimationController _glowController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _shakeAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut),
    );
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _slideController.forward();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _shakeController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _triggerShake() {
    _shakeController.reset();
    _shakeController.forward();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<auth.AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    final error = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _errorMessage = error;
        _isLoading = false;
      });
      _triggerShake();
      return;
    }

    if (authProvider.user != null) {
      cartProvider.listenCart(authProvider.user!.uid);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final isDesktop = screenWidth >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0a1a10),
      body: isDesktop
          ? _buildDesktopLayout(size)
          : _buildMobileLayout(size),
    );
  }

  // ── Desktop: split-screen ──────────────────────────────────
  Widget _buildDesktopLayout(Size size) {
    return Row(
      children: [
        // ── Left branding panel ──
        Expanded(
          flex: 5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0d2216),
                  Color(0xFF0a1a10),
                  Color(0xFF0f2a1a),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Glow orb top-right
                Positioned(
                  top: -80,
                  right: -80,
                  child: AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (_, __) => Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          const Color(0xFF36e27b)
                              .withValues(alpha: 0.12 * _glowAnimation.value),
                          const Color(0xFF36e27b)
                              .withValues(alpha: 0.03 * _glowAnimation.value),
                          Colors.transparent,
                        ]),
                      ),
                    ),
                  ),
                ),
                // Glow orb bottom-left
                Positioned(
                  bottom: -60,
                  left: -60,
                  child: AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (_, __) => Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          const Color(0xFF36e27b)
                              .withValues(alpha: 0.06 * _glowAnimation.value),
                          Colors.transparent,
                        ]),
                      ),
                    ),
                  ),
                ),
                // Content
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(60),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo
                        AnimatedBuilder(
                          animation: _glowAnimation,
                          builder: (_, __) => Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              color: const Color(0xFF36e27b).withValues(alpha: 0.1),
                              border: Border.all(
                                color: const Color(0xFF36e27b).withValues(
                                    alpha: 0.2 + 0.15 * _glowAnimation.value),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF36e27b).withValues(
                                      alpha: 0.18 * _glowAnimation.value),
                                  blurRadius: 40,
                                  spreadRadius: 8,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Image.asset(
                                'assets/images/logo_1.png',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.sports,
                                  color: Color(0xFF36e27b),
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'SPORTIFY',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 42,
                            color: Colors.white,
                            letterSpacing: 8,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Gear Up. Level Up.',
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF7aad8e),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 50),
                        // Hero image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            'assets/images/shoes1.jpg',
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 220,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1b2e23),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.sports_basketball_outlined,
                                color: Color(0xFF36e27b),
                                size: 64,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        // Feature chips
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _featureChip(Icons.local_fire_department_outlined, 'Trending'),
                            const SizedBox(width: 16),
                            _featureChip(Icons.verified_outlined, 'Authentic'),
                            const SizedBox(width: 16),
                            _featureChip(Icons.delivery_dining_outlined, 'Fast Delivery'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Right form panel ──
        Expanded(
          flex: 4,
          child: Container(
            color: const Color(0xFF0a1a10),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _buildFormContent(isDesktop: true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Mobile: single column ──────────────────────────────────
  Widget _buildMobileLayout(Size size) {
    return Stack(
      children: [
        // Glow orbs
        Positioned(
          top: -size.height * 0.15,
          right: -size.width * 0.2,
          child: AnimatedBuilder(
            animation: _glowAnimation,
            builder: (_, __) => Container(
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFF36e27b)
                      .withValues(alpha: 0.08 * _glowAnimation.value),
                  const Color(0xFF36e27b)
                      .withValues(alpha: 0.02 * _glowAnimation.value),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -size.height * 0.1,
          left: -size.width * 0.15,
          child: AnimatedBuilder(
            animation: _glowAnimation,
            builder: (_, __) => Container(
              width: size.width * 0.5,
              height: size.width * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFF36e27b)
                      .withValues(alpha: 0.05 * _glowAnimation.value),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
        ),
        SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: _buildFormContent(isDesktop: false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Shared form content ────────────────────────────────────
  Widget _buildFormContent({required bool isDesktop}) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isDesktop) ...[
            SizedBox(height: MediaQuery.of(context).size.height * 0.04),
            // Mobile logo
            Center(
              child: AnimatedBuilder(
                animation: _glowAnimation,
                builder: (_, __) => Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: const Color(0xFF36e27b).withValues(alpha: 0.1),
                    border: Border.all(
                      color: const Color(0xFF36e27b).withValues(
                          alpha: 0.2 + 0.15 * _glowAnimation.value),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF36e27b).withValues(
                            alpha: 0.15 * _glowAnimation.value),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/logo_1.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.sports,
                        color: Color(0xFF36e27b),
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'SPORTIFY',
                style: GoogleFonts.bebasNeue(
                  fontSize: 28,
                  color: Colors.white,
                  letterSpacing: 6,
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.04),
          ],

          // Title
          Text(
            'Welcome Back',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: isDesktop ? 32 : 28,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign in to continue shopping',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: isDesktop ? 16 : 15,
            ),
          ),
          SizedBox(height: isDesktop ? 36 : MediaQuery.of(context).size.height * 0.04),

          // Email
          _buildTextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            label: 'Email address',
            hint: 'you@example.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Please enter your email';
              if (!value.contains('@') || !value.contains('.')) return 'Please enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 18),

          // Password
          _buildTextField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                color: const Color(0xFF7aad8e),
                size: 21,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
          ),

          // Forgot password
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Password reset coming soon!'),
                    backgroundColor: const Color(0xFF1b2e23),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xFF36e27b), width: 0.5),
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
              child: Text(
                'Forgot Password?',
                style: GoogleFonts.splineSans(
                  color: const Color(0xFF36e27b),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Error
          if (_errorMessage != null) ...[
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (_, __) {
                final offset = sin(_shakeAnimation.value * pi * 4) *
                    (1 - _shakeAnimation.value) * 8;
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: _errorBanner(_errorMessage!),
                );
              },
            ),
            const SizedBox(height: 16),
          ] else
            const SizedBox(height: 24),

          // Login button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF36e27b),
                foregroundColor: Colors.black,
                disabledBackgroundColor: const Color(0xFF36e27b).withValues(alpha: 0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    )
                  : Text(
                      'Login',
                      style: GoogleFonts.splineSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 28),

          // OR divider
          _orDivider(),

          const SizedBox(height: 28),

          // Google
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Google sign-in coming soon!'),
                    backgroundColor: const Color(0xFF1b2e23),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xFF36e27b), width: 0.5),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.g_mobiledata_rounded, color: Colors.white, size: 26),
              label: Text(
                'Continue with Google',
                style: GoogleFonts.splineSans(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFF1b2e23).withValues(alpha: 0.6),
                side: BorderSide(
                  color: const Color(0xFF36e27b).withValues(alpha: 0.2),
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Sign up link
          Center(
            child: RichText(
              text: TextSpan(
                text: "Don't have an account? ",
                style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e), fontSize: 14),
                children: [
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/sign_up'),
                      child: Text(
                        'Sign Up',
                        style: GoogleFonts.splineSans(
                          color: const Color(0xFF36e27b),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Reusable widgets ───────────────────────────────────────

  Widget _featureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF142218),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF36e27b).withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF36e27b), size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.transparent,
                const Color(0xFF36e27b).withValues(alpha: 0.2),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.transparent,
                const Color(0xFF36e27b).withValues(alpha: 0.2),
                Colors.transparent,
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _errorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2a1015),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFe23636).withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFe23636).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.error_outline_rounded, color: Color(0xFFe23636), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.splineSans(
                color: const Color(0xFFe86060),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    FocusNode? focusNode,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: GoogleFonts.splineSans(color: Colors.white, fontSize: 15),
      cursorColor: const Color(0xFF36e27b),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.splineSans(color: const Color(0xFF7aad8e), fontSize: 14),
        hintStyle: GoogleFonts.splineSans(color: const Color(0xFF4a7a5e), fontSize: 14),
        prefixIcon: Container(
          margin: const EdgeInsets.only(left: 14, right: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF36e27b).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF36e27b), size: 20),
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFF142218),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1e3526), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1e3526), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF36e27b), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: const Color(0xFFe23636).withValues(alpha: 0.6), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFe23636), width: 1.5),
        ),
        errorStyle: GoogleFonts.splineSans(color: const Color(0xFFe86060), fontSize: 12),
      ),
    );
  }
}
