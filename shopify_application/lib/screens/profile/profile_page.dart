import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';
import 'package:shopify_application/models/history_provider.dart';
import 'package:shopify_application/models/wishlist_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoggingOut = false;
  bool _isUploadingPhoto = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndUploadPhoto(auth.AuthProvider authProvider) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF0f2218),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF1e3526),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Change Profile Photo',
                style: GoogleFonts.splineSans(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _photoOption(
                ctx,
                icon: Icons.camera_alt_outlined,
                label: 'Take Photo',
                source: ImageSource.camera,
              ),
              _photoOption(
                ctx,
                icon: Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                source: ImageSource.gallery,
              ),
              if (authProvider.profileImageUrl != null &&
                  authProvider.profileImageUrl!.isNotEmpty)
                _photoOption(
                  ctx,
                  icon: Icons.delete_outline,
                  label: 'Remove Photo',
                  source: ImageSource.gallery,
                  isRemove: true,
                ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    // Handle remove photo
    if (authProvider.profileImageUrl != null &&
        authProvider.profileImageUrl!.isNotEmpty &&
        source == ImageSource.gallery) {
      // Check if they tapped remove - we'll use a different approach
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (image == null) return;

      setState(() => _isUploadingPhoto = true);

      final error = await authProvider.uploadProfilePhoto(File(image.path));

      if (!mounted) return;

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload: $error'),
            backgroundColor: const Color(0xFFe23636),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile photo updated!'),
            backgroundColor: const Color(0xFF36e27b),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Widget _photoOption(BuildContext ctx,
      {required IconData icon,
      required String label,
      required ImageSource source,
      bool isRemove = false}) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isRemove
              ? const Color(0xFFe23636).withValues(alpha: 0.1)
              : const Color(0xFF36e27b).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isRemove ? const Color(0xFFe23636) : const Color(0xFF36e27b),
          size: 20,
        ),
      ),
      title: Text(
        label,
        style: GoogleFonts.splineSans(
          color: isRemove ? const Color(0xFFe23636) : Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () => Navigator.pop(ctx, source),
    );
  }

  Future<void> _logout(BuildContext context) async {
    setState(() => _isLoggingOut = true);
    try {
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
            backgroundColor: const Color(0xFFe23636),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  void _showEditFieldDialog({
    required String title,
    required String currentValue,
    required Function(String) onSave,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0f2218),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.splineSans(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: GoogleFonts.splineSans(color: Colors.white, fontSize: 15),
          cursorColor: const Color(0xFF36e27b),
          decoration: InputDecoration(
            hintText: 'Enter $title',
            hintStyle: GoogleFonts.splineSans(color: const Color(0xFF4a7a5e)),
            filled: true,
            fillColor: const Color(0xFF142218),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF1e3526)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                  color: Color(0xFF36e27b), width: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e))),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text.trim());
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF36e27b),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Save',
                style: GoogleFonts.splineSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(auth.AuthProvider authProvider) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0f2218),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Change Password',
          style: GoogleFonts.splineSans(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogTextField(
                controller: currentController,
                label: 'Current Password',
                obscure: true,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              _dialogTextField(
                controller: newController,
                label: 'New Password',
                obscure: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (v.length < 6) return 'Min 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _dialogTextField(
                controller: confirmController,
                label: 'Confirm New Password',
                obscure: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (v != newController.text) return 'Passwords don\'t match';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e))),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              final error = await authProvider.changePassword(
                currentController.text,
                newController.text,
              );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      error ?? 'Password changed!'),
                  backgroundColor: error == null
                      ? const Color(0xFF36e27b)
                      : const Color(0xFFe23636),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF36e27b),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Update',
                style: GoogleFonts.splineSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _dialogTextField({
    required TextEditingController controller,
    required String label,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.splineSans(color: Colors.white, fontSize: 14),
      cursorColor: const Color(0xFF36e27b),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.splineSans(color: const Color(0xFF7aad8e)),
        filled: true,
        fillColor: const Color(0xFF142218),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1e3526)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF36e27b), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFe23636)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFFe23636), width: 1.5),
        ),
      ),
    );
  }

  void _showGenderPicker(auth.AuthProvider authProvider) {
    final genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0f2218),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF1e3526),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Select Gender',
                style: GoogleFonts.splineSans(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...genders.map((g) => ListTile(
                  title: Text(
                    g,
                    style: GoogleFonts.splineSans(
                      color: authProvider.gender == g
                          ? const Color(0xFF36e27b)
                          : Colors.white,
                      fontWeight: authProvider.gender == g
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: authProvider.gender == g
                      ? const Icon(Icons.check, color: Color(0xFF36e27b))
                      : null,
                  onTap: () {
                    authProvider.updateGender(g);
                    Navigator.pop(ctx);
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0f2218),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout',
            style: GoogleFonts.splineSans(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _logout(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFe23636),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Logout',
                style: GoogleFonts.splineSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<auth.AuthProvider>(context);
    final user = authProvider.user;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 800;

    if (user == null) return _buildNotLoggedIn();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Profile header
          _buildProfileHeader(authProvider, isDesktop),
          const SizedBox(height: 8),
          // Stats
          _buildStatsRow(authProvider),
          const SizedBox(height: 8),
          // Account section
          _buildSectionHeader('Account'),
          _buildSettingTile(
            icon: Icons.person_outline_rounded,
            title: 'Edit Name',
            subtitle: authProvider.displayName,
            onTap: () => _showEditFieldDialog(
              title: 'Display Name',
              currentValue: authProvider.displayName,
              onSave: (v) => authProvider.updateDisplayName(v),
            ),
          ),
          _buildSettingTile(
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: authProvider.email,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                      'Email change requires re-authentication'),
                  backgroundColor: const Color(0xFF142218),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: Color(0xFF36e27b), width: 0.5)),
                ),
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            subtitle:
                authProvider.phone.isEmpty ? 'Add phone number' : authProvider.phone,
            onTap: () => _showEditFieldDialog(
              title: 'Phone Number',
              currentValue: authProvider.phone,
              onSave: (v) => authProvider.updatePhone(v),
              keyboardType: TextInputType.phone,
            ),
          ),
          _buildSettingTile(
            icon: Icons.person_outline,
            title: 'Gender',
            subtitle:
                authProvider.gender.isEmpty ? 'Select gender' : authProvider.gender,
            onTap: () => _showGenderPicker(authProvider),
          ),
          _buildSettingTile(
            icon: Icons.cake_outlined,
            title: 'Birthday',
            subtitle: authProvider.birthday.isEmpty
                ? 'Add birthday'
                : authProvider.birthday,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime(2000),
                firstDate: DateTime(1920),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                final formatted =
                    '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                authProvider.updateBirthday(formatted);
              }
            },
          ),
          _buildSettingTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Update your password',
            onTap: () => _showChangePasswordDialog(authProvider),
          ),

          const SizedBox(height: 8),
          _buildSectionHeader('Preferences'),
          _buildSettingTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage push notifications',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Notification settings coming soon!'),
                  backgroundColor: const Color(0xFF142218),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: Color(0xFF36e27b), width: 0.5)),
                ),
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.language_outlined,
            title: 'Language',
            subtitle: 'English',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Language settings coming soon!'),
                  backgroundColor: const Color(0xFF142218),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: Color(0xFF36e27b), width: 0.5)),
                ),
              );
            },
          ),

          const SizedBox(height: 8),
          _buildSectionHeader('Support'),
          _buildSettingTile(
            icon: Icons.help_outline_rounded,
            title: 'Help Center',
            subtitle: 'FAQ and support',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Help center coming soon!'),
                  backgroundColor: const Color(0xFF142218),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: Color(0xFF36e27b), width: 0.5)),
                ),
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.support_agent_outlined,
            title: 'Customer Service',
            subtitle: 'Chat with us',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Chat support coming soon!'),
                  backgroundColor: const Color(0xFF142218),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: Color(0xFF36e27b), width: 0.5)),
                ),
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.info_outline_rounded,
            title: 'About Sportify',
            subtitle: 'Version 1.0.0',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Sportify',
              applicationVersion: '1.0.0',
              applicationIcon: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0xFF36e27b).withValues(alpha: 0.1),
                  border: Border.all(
                      color: const Color(0xFF36e27b).withValues(alpha: 0.3)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/logo_1.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.sports,
                        color: Color(0xFF36e27b)),
                  ),
                ),
              ),
              children: [
                Text(
                  'Premium sports equipment and apparel for athletes who demand the best.',
                  style: GoogleFonts.splineSans(
                      color: const Color(0xFF7aad8e), fontSize: 14),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Logout
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: GestureDetector(
              onTap: () => _confirmLogout(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFe23636).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFFe23636).withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoggingOut)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFe23636),
                        ),
                      )
                    else ...[
                      const Icon(Icons.logout_rounded,
                          color: Color(0xFFe23636), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Logout',
                        style: GoogleFonts.splineSans(
                          color: const Color(0xFFe23636),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(auth.AuthProvider authProvider, bool isDesktop) {
    final initials = authProvider.displayName.isNotEmpty
        ? authProvider.displayName.substring(0, 1).toUpperCase()
        : '?';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, isDesktop ? 20 : 28, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0f2a1a), Color(0xFF0D1F14)],
        ),
      ),
      child: Column(
        children: [
          // Avatar with upload
          GestureDetector(
            onTap: () => _pickAndUploadPhoto(authProvider),
            child: Stack(
              children: [
                // Profile image or initials
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1e3526),
                    border: Border.all(
                      color: const Color(0xFF36e27b),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFF36e27b).withValues(alpha: 0.25),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: authProvider.profileImageUrl != null &&
                            authProvider.profileImageUrl!.isNotEmpty
                        ? Image.network(
                            authProvider.profileImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                initials,
                                style: GoogleFonts.bebasNeue(
                                  fontSize: 44,
                                  color: const Color(0xFF36e27b),
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              initials,
                              style: GoogleFonts.bebasNeue(
                                fontSize: 44,
                                color: const Color(0xFF36e27b),
                              ),
                            ),
                          ),
                  ),
                ),
                // Camera icon
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF36e27b),
                      border: Border.all(color: const Color(0xFF0D1F14), width: 2),
                    ),
                    child: _isUploadingPhoto
                        ? const Padding(
                            padding: EdgeInsets.all(6),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : const Icon(Icons.camera_alt,
                            size: 16, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            authProvider.displayName,
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            authProvider.email,
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 14,
            ),
          ),
          if (authProvider.phone.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              authProvider.phone,
              style: GoogleFonts.splineSans(
                color: const Color(0xFF7aad8e),
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow(auth.AuthProvider authProvider) {
    return Consumer3<WishlistProvider, HistoryProvider, CartProvider>(
      builder: (context, wishlist, history, cart, _) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF142218),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1e3526), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _statColumn('${history.orderCount}', 'Orders'),
            _statDivider(),
            _statColumn('${wishlist.count}', 'Wishlist'),
            _statDivider(),
            _statColumn('\$${history.totalSpent.toStringAsFixed(0)}', 'Spent'),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.bebasNeue(
              fontSize: 24, color: const Color(0xFF36e27b)),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.splineSans(
            color: const Color(0xFF7aad8e),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 30,
      color: const Color(0xFF1e3526),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  const Color(0xFF1e3526),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF142218),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF1e3526), width: 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (iconColor ?? const Color(0xFF36e27b))
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon,
                    color: iconColor ?? const Color(0xFF36e27b), size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.splineSans(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.splineSans(
                        color: const Color(0xFF7aad8e),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF4a7a5e), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotLoggedIn() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF142218),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                  color: const Color(0xFF36e27b).withValues(alpha: 0.15)),
            ),
            child: Icon(
              Icons.person_off_outlined,
              size: 56,
              color: const Color(0xFF7aad8e).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Not Logged In',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Login to manage your profile',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 200,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF36e27b),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                'Go to Login',
                style: GoogleFonts.splineSans(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
