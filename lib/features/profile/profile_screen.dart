import 'dart:io';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _passwordFormKey = GlobalKey<FormState>();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, BuildContext sheetCtx) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked == null || !mounted) return;
    await context.read<InventoryProvider>().setLocalAvatar(picked.path);
    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated')),
      );
    }
  }

  void _showPhotoDialog() {
    final urlCtrl = TextEditingController();
    final presets = [
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=300',
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300',
      'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=300',
      'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=300',
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300',
      'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=300',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Profile photo',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Вибір з камери або галереї (як на макеті з ЛР №2)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.primaryYellow.withValues(alpha: 0.25),
                      child: const Icon(Icons.camera_alt_outlined,
                          color: AppTheme.darkCharcoal),
                    ),
                    title: const Text('Take a photo',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Smartphone camera'),
                    onTap: () => _pickImage(ImageSource.camera, ctx),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.primaryYellow.withValues(alpha: 0.25),
                      child: const Icon(Icons.photo_library_outlined,
                          color: AppTheme.darkCharcoal),
                    ),
                    title: const Text('Choose from gallery',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('PNG or JPG'),
                    onTap: () => _pickImage(ImageSource.gallery, ctx),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Or choose preset avatar',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 54,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => urlCtrl.text = presets[i],
                  child: CircleAvatar(
                    radius: 26,
                    backgroundImage: NetworkImage(presets[i]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(
                labelText: 'HTTPS image URL',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Save',
              onPressed: () async {
                if (urlCtrl.text.trim().isEmpty) return;
                await context.read<InventoryProvider>().setLocalAvatar(null);
                if (!mounted) return;
                final ok = await context
                    .read<AuthProvider>()
                    .updatePhoto(urlCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted && ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile photo updated')),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleUpdatePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.changePassword(
      _currentPasswordCtrl.text,
      _newPasswordCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      _currentPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password successfully updated')),
      );
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.dangerRed,
          content: Text(auth.errorMessage!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final localAvatar = context.watch<InventoryProvider>().localAvatarPath;
    final user = auth.currentUser;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : 'User';
    final email = user?.email ?? '';
    final photoUrl = user?.photoURL;

    ImageProvider? avatarProvider;
    if (localAvatar != null && localAvatar.isNotEmpty) {
      avatarProvider = FileImage(File(localAvatar));
    } else if (photoUrl != null && photoUrl.isNotEmpty) {
      avatarProvider = NetworkImage(photoUrl);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppTheme.primaryYellow,
                  backgroundImage: avatarProvider,
                  child: avatarProvider == null
                      ? const Icon(Icons.person,
                          size: 40, color: AppTheme.darkCharcoal)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _showPhotoDialog,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryYellow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_outlined,
                          size: 16, color: AppTheme.darkCharcoal),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              email,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Form(
                key: _passwordFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Security · password change',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Current password',
                      hintText: 'Enter current password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: _currentPasswordCtrl,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'New password',
                      hintText: 'Minimum 6 characters',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: _newPasswordCtrl,
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Minimum 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    CustomButton(
                      text: 'Update password',
                      isLoading: auth.isLoading,
                      onPressed: _handleUpdatePassword,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.dangerRed,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  await context.read<AuthProvider>().signOut();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Log out of account'),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                FirebaseCrashlytics.instance.log('Manual test crash triggered');
                FirebaseCrashlytics.instance.crash();
              },
              child: const Text(
                'Test Crashlytics Error',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}