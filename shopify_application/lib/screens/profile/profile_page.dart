import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';
import 'package:shopify_application/models/wishlist_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoggingOut = false;

  Future<void> _logout(BuildContext context) async {
    setState(() => _isLoggingOut = true);

    try {
      // Clear local cart before logout
      Provider.of<CartProvider>(context, listen: false).clearLocalCart();
      await Provider.of<auth.AuthProvider>(context, listen: false).logout();

      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, '/login', (route) => false);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to logout: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1b2e23),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Edit Display Name',
          style: GoogleFonts.splineSans(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          cursorColor: const Color(0xFF36e27b),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle:
                const TextStyle(color: Color(0xFF95c6a9)),
            filled: true,
            fillColor: const Color(0xFF254632),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF36e27b)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.splineSans(
                  color: const Color(0xFF95c6a9)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // In a full app, save to Firestore here
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Name updated!'),
                  backgroundColor: Colors.green.shade700,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF36e27b),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Save',
                style: GoogleFonts.splineSans(
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<auth.AuthProvider>(context);
    final user = authProvider.user;
    final email = user?.email ?? 'Not logged in';
    final displayName = user?.displayName ?? email.split('@').first;
    final initials = displayName.isNotEmpty
        ? displayName.substring(0, 1).toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: const Color(0xFF122118),
      body: user == null
          ? _buildNotLoggedIn(context)
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1b3224),
                          Color(0xFF0D1F14),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        GestureDetector(
                          onTap: () =>
                              _showEditNameDialog(context, displayName),
                          child: Stack(
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF254632),
                                  border: Border.all(
                                    color: const Color(0xFF36e27b),
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF36e27b)
                                          .withValues(alpha: 0.25),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    initials,
                                    style: GoogleFonts.bebasNeue(
                                      fontSize: 40,
                                      color: const Color(0xFF36e27b),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF36e27b),
                                  ),
                                  child: const Icon(Icons.edit,
                                      size: 14, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          displayName,
                          style: GoogleFonts.splineSans(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF95c6a9),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Stats row
                        Consumer<WishlistProvider>(
                          builder: (context, wishlist, _) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _statBadge('0', 'Orders'),
                              Container(
                                width: 1,
                                height: 30,
                                color: Colors.white24,
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 20),
                              ),
                              _statBadge(
                                  '${wishlist.count}', 'Wishlist'),
                              Container(
                                width: 1,
                                height: 30,
                                color: Colors.white24,
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 20),
                              ),
                              _statBadge('0', 'Reviews'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Account section
                  _buildSectionHeader('Account'),
                  _buildListTile(
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    onTap: () =>
                        _showEditNameDialog(context, displayName),
                  ),
                  _buildListTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order History',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Order history coming soon!'),
                          backgroundColor: Colors.grey.shade800,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                  ),
                  _buildListTile(
                    icon: Icons.location_on_outlined,
                    title: 'Saved Addresses',
                    onTap: () {},
                  ),
                  _buildListTile(
                    icon: Icons.credit_card_outlined,
                    title: 'Payment Methods',
                    onTap: () {},
                  ),

                  const SizedBox(height: 8),

                  // Support section
                  _buildSectionHeader('Support'),
                  _buildListTile(
                    icon: Icons.help_outline,
                    title: 'Help Center',
                    onTap: () {},
                  ),
                  _buildListTile(
                    icon: Icons.support_agent_outlined,
                    title: 'Customer Service',
                    onTap: () {},
                  ),
                  _buildListTile(
                    icon: Icons.star_outline,
                    title: 'Rate the App',
                    onTap: () {},
                  ),
                  _buildListTile(
                    icon: Icons.info_outline,
                    title: 'About Sportify',
                    onTap: () {},
                  ),

                  const SizedBox(height: 8),

                  // Logout
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1b2e23),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.logout,
                              color: Colors.redAccent, size: 20),
                        ),
                        title: Text(
                          'Logout',
                          style: GoogleFonts.splineSans(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: _isLoggingOut
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.redAccent,
                                ),
                              )
                            : const Icon(Icons.arrow_forward_ios,
                                color: Colors.redAccent, size: 14),
                        onTap: () => _confirmLogout(context),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // App version
                  Text(
                    'Sportify v1.0.0',
                    style: GoogleFonts.splineSans(
                      color: const Color(0xFF95c6a9).withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1b2e23),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Logout',
            style: GoogleFonts.splineSans(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.splineSans(color: const Color(0xFF95c6a9)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.splineSans(
                    color: const Color(0xFF95c6a9))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _logout(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Logout',
                style: GoogleFonts.splineSans(
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildNotLoggedIn(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined,
              size: 80,
              color: const Color(0xFF95c6a9).withValues(alpha: 0.4)),
          const SizedBox(height: 20),
          Text(
            'Not Logged In',
            style: GoogleFonts.splineSans(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Login to manage your profile',
            style: GoogleFonts.splineSans(
                color: const Color(0xFF95c6a9), fontSize: 14),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/login'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF36e27b),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(
                  horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Go to Login',
                style: GoogleFonts.splineSans(
                    fontWeight: FontWeight.bold, fontSize: 15)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.splineSans(
              color: const Color(0xFF95c6a9),
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(
                color: Colors.white.withValues(alpha: 0.08), thickness: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1b2e23),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF254632),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                color: iconColor ?? const Color(0xFF36e27b), size: 20),
          ),
          title: Text(
            title,
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios,
              color: Colors.white38, size: 14),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _statBadge(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.bebasNeue(
              fontSize: 22, color: const Color(0xFF36e27b)),
        ),
        Text(
          label,
          style: GoogleFonts.splineSans(
              color: const Color(0xFF95c6a9), fontSize: 11),
        ),
      ],
    );
  }
}
