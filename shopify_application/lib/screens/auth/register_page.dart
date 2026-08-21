import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  DateTime? _selectedDate;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptTerms = false;
  String? _errorMessage;

  double _passwordStrength = 0;
  String _passwordStrengthText = '';
  Color _passwordStrengthColor = Colors.transparent;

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

    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _slideController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _glowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);

    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _shakeAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut));
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.7)
        .animate(CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));

    _passwordController.addListener(_evaluatePasswordStrength);

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _slideController.forward();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _shakeController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _evaluatePasswordStrength() {
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() {
        _passwordStrength = 0;
        _passwordStrengthText = '';
        _passwordStrengthColor = Colors.transparent;
      });
      return;
    }

    double strength = 0;
    if (password.length >= 6) strength += 0.25;
    if (password.length >= 8) strength += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.25;
    if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.125;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.125;

    String text;
    Color color;
    if (strength <= 0.25) {
      text = 'Weak';
      color = const Color(0xFFe23636);
    } else if (strength <= 0.5) {
      text = 'Fair';
      color = const Color(0xFFe6a23c);
    } else if (strength <= 0.75) {
      text = 'Good';
      color = const Color(0xFF36e27b).withValues(alpha: 0.7);
    } else {
      text = 'Strong';
      color = const Color(0xFF36e27b);
    }

    setState(() {
      _passwordStrength = strength;
      _passwordStrengthText = text;
      _passwordStrengthColor = color;
    });
  }

  void _triggerShake() {
    _shakeController.reset();
    _shakeController.forward();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF36e27b),
              surface: Color(0xFF142218),
              onSurface: Colors.white,
            ),
            dialogTheme: DialogThemeData(backgroundColor: const Color(0xFF0f2218)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptTerms) {
      setState(() => _errorMessage = 'Please accept the Terms & Conditions');
      _triggerShake();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<auth.AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    final error = await authProvider.register(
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
    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0a1a10),
      body: isDesktop ? _buildDesktopLayout(size) : _buildMobileLayout(size),
    );
  }

  // ── Desktop split-screen ───────────────────────────────────
  Widget _buildDesktopLayout(Size size) {
    return Row(
      children: [
        // Left branding panel
        Expanded(
          flex: 5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0d2216), Color(0xFF0a1a10), Color(0xFF0f2a1a)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -80,
                  left: -80,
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
                Positioned(
                  bottom: -60,
                  right: -60,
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
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(60),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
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
                                  color: const Color(0xFF36e27b)
                                      .withValues(alpha: 0.18 * _glowAnimation.value),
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
                          'Join the Movement',
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF7aad8e),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 50),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            'assets/images/jersey1.jpg',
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _featureChip(Icons.verified_outlined, 'Secure'),
                            const SizedBox(width: 16),
                            _featureChip(Icons.bolt_outlined, 'Quick Setup'),
                            const SizedBox(width: 16),
                            _featureChip(Icons.card_giftcard_outlined, 'Welcome Bonus'),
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

        // Right form panel
        Expanded(
          flex: 4,
          child: Container(
            color: const Color(0xFF0a1a10),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _buildFormContent(isDesktop: true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Mobile single column ───────────────────────────────────
  Widget _buildMobileLayout(Size size) {
    return Stack(
      children: [
        Positioned(
          top: -size.height * 0.12,
          left: -size.width * 0.2,
          child: AnimatedBuilder(
            animation: _glowAnimation,
            builder: (_, __) => Container(
              width: size.width * 0.55,
              height: size.width * 0.55,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFF36e27b)
                      .withValues(alpha: 0.07 * _glowAnimation.value),
                  const Color(0xFF36e27b)
                      .withValues(alpha: 0.02 * _glowAnimation.value),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -size.height * 0.08,
          right: -size.width * 0.12,
          child: AnimatedBuilder(
            animation: _glowAnimation,
            builder: (_, __) => Container(
              width: size.width * 0.45,
              height: size.width * 0.45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFF36e27b)
                      .withValues(alpha: 0.04 * _glowAnimation.value),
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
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
    final topSpacing = isDesktop ? 0.0 : MediaQuery.of(context).size.height * 0.03;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: topSpacing),

          // Back button (desktop only — on mobile we rely on scaffold back)
          if (isDesktop)
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1b2e23).withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF36e27b).withValues(alpha: 0.15),
                  ),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              ),
            ),

          if (!isDesktop) ...[
            // Back button mobile
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1b2e23).withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF36e27b).withValues(alpha: 0.15),
                  ),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.03),
          ],

          // Title
          Text(
            'Create Account',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: isDesktop ? 32 : 28,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Join Sportify and start your journey',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: isDesktop ? 16 : 15,
            ),
          ),
          SizedBox(height: isDesktop ? 32 : MediaQuery.of(context).size.height * 0.03),

          // ── Section: Personal Information ──
          _sectionHeader(Icons.person_outline_rounded, 'Personal Information'),
          const SizedBox(height: 16),

          // First / Last name side-by-side
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _firstNameController,
                  label: 'First Name',
                  hint: 'John',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (v.trim().length < 2) return 'Min 2 chars';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildTextField(
                  controller: _lastNameController,
                  label: 'Last Name',
                  hint: 'Doe',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (v.trim().length < 2) return 'Min 2 chars';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Phone
          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            hint: '+1 (555) 123-4567',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter your phone number';
              if (v.replaceAll(RegExp(r'[^0-9+]'), '').length < 7) return 'Enter a valid phone number';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Date of birth
          GestureDetector(
            onTap: _pickDate,
            child: AbsorbPointer(
              child: _buildTextField(
                controller: TextEditingController(
                  text: _selectedDate != null
                      ? '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}'
                      : '',
                ),
                label: 'Date of Birth',
                hint: 'DD/MM/YYYY',
                icon: Icons.cake_outlined,
                textInputAction: TextInputAction.next,
                suffixIcon: const Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(Icons.calendar_today_outlined, color: Color(0xFF7aad8e), size: 20),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Section: Account Security ──
          _sectionHeader(Icons.shield_outlined, 'Account Security'),
          const SizedBox(height: 16),

          // Email
          _buildTextField(
            controller: _emailController,
            label: 'Email address',
            hint: 'you@example.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter your email';
              if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Password
          _buildTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Create a strong password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                color: const Color(0xFF7aad8e),
                size: 21,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter a password';
              if (v.length < 6) return 'Min 6 characters';
              return null;
            },
          ),

          // Strength indicator
          if (_passwordController.text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _passwordStrength,
                      backgroundColor: const Color(0xFF1e3526),
                      valueColor: AlwaysStoppedAnimation<Color>(_passwordStrengthColor),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _passwordStrengthText,
                  style: GoogleFonts.splineSans(
                    color: _passwordStrengthColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),

          // Confirm password
          _buildTextField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.done,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                color: const Color(0xFF7aad8e),
                size: 21,
              ),
              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please confirm your password';
              if (v != _passwordController.text) return 'Passwords do not match';
              return null;
            },
          ),

          const SizedBox(height: 24),

          // Terms
          GestureDetector(
            onTap: () => setState(() => _acceptTerms = !_acceptTerms),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: _acceptTerms ? const Color(0xFF36e27b) : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _acceptTerms ? const Color(0xFF36e27b) : const Color(0xFF4a7a5e),
                      width: 1.5,
                    ),
                  ),
                  child: _acceptTerms
                      ? const Icon(Icons.check_rounded, color: Colors.black, size: 16)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: 'I agree to the ',
                      style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e), fontSize: 13),
                      children: [
                        TextSpan(
                          text: 'Terms of Service',
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF36e27b),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF36e27b),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Error
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (_, __) {
                final offset =
                    sin(_shakeAnimation.value * pi * 4) * (1 - _shakeAnimation.value) * 8;
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: _errorBanner(_errorMessage!),
                );
              },
            ),
            const SizedBox(height: 16),
          ] else
            const SizedBox(height: 8),

          // Sign Up button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _signUp,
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
                      'Create Account',
                      style: GoogleFonts.splineSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // OR divider
          _orDivider(),

          const SizedBox(height: 24),

          // Google
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Google sign-up coming soon!'),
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
                'Sign up with Google',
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

          const SizedBox(height: 28),

          // Login link
          Center(
            child: RichText(
              text: TextSpan(
                text: 'Already have an account? ',
                style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e), fontSize: 14),
                children: [
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                      child: Text(
                        'Login',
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

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF36e27b).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF36e27b), size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.splineSans(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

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
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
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
