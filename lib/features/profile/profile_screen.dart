import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../data/repositories/auth_repository.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authRepository = AuthRepository();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _isUpdatingPassword = false;
  bool _passwordSubmitted = false;
  bool _notificationsEnabled = true;

  static const _presetAvatars = [
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
    'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
  ];

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _showPhotoOptions() {
    final photoFormKey = GlobalKey<FormState>();
    final urlController = TextEditingController(
      text: _authRepository.currentUser?.photoURL ?? '',
    );
    String previewUrl = urlController.text.trim();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: photoFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile photo (HTTPS)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkCharcoal),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Select a preset avatar or enter a custom HTTPS link:',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _presetAvatars.map((url) {
                    final isSelected = previewUrl == url;
                    return GestureDetector(
                      onTap: () {
                        setModalState(() {
                          urlController.text = url;
                          previewUrl = url;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppTheme.primaryYellow : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 26,
                          backgroundColor: AppTheme.borderLight,
                          backgroundImage: NetworkImage(url),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Custom HTTPS URL',
                  hintText: 'https://example.com/avatar.jpg',
                  prefixIcon: Icons.link,
                  controller: urlController,
                  keyboardType: TextInputType.url,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a URL or select an avatar above';
                    }
                    if (!value.trim().startsWith('https://')) {
                      return 'URL must start with https://';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Save photo',
                  onPressed: () async {
                    if (!photoFormKey.currentState!.validate()) return;
                    final url = urlController.text.trim();
                    Navigator.of(ctx).pop();
                    await _applyNewPhoto(url);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _applyNewPhoto(String url) async {
    try {
      await _authRepository.updatePhotoUrl(url);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated successfully')),
        );
      }
    } on AuthExceptionMessage catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.dangerRed, content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _updatePassword() async {
    setState(() => _passwordSubmitted = true);
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUpdatingPassword = true);

    try {
      await _authRepository.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );
      _currentPasswordController.clear();
      _newPasswordController.clear();
      setState(() => _passwordSubmitted = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.darkCharcoal,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('Password successfully updated', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        );
      }
    } on AuthExceptionMessage catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.dangerRed,
            content: Text(e.message, style: const TextStyle(color: Colors.white)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPassword = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authRepository.currentUser;
    final displayName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : 'HomeTools User';
    final email = user?.email ?? 'Unknown email';
    final photoUrl = user?.photoURL;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profile',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.darkCharcoal),
            ),
            const SizedBox(height: 20),

            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _showPhotoOptions,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppTheme.borderLight,
                          backgroundImage:
                              (photoUrl != null && photoUrl.isNotEmpty) ? NetworkImage(photoUrl) : null,
                          onBackgroundImageError: (photoUrl != null && photoUrl.isNotEmpty)
                              ? (_, __) {}
                              : null,
                          child: (photoUrl == null || photoUrl.isEmpty)
                              ? const Icon(Icons.person, size: 48, color: AppTheme.darkCharcoal)
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryYellow,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 16, color: AppTheme.darkCharcoal),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkCharcoal),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppTheme.darkCharcoal,
                activeTrackColor: AppTheme.primaryYellow,
                title: const Text(
                  'Push notifications',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.darkCharcoal),
                ),
                subtitle: const Text(
                  'Reminders about borrowed tools',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                value: _notificationsEnabled,
                onChanged: (val) => setState(() => _notificationsEnabled = val),
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: _passwordSubmitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Security · password change',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkCharcoal),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Current password',
                      hintText: 'Enter current password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: _currentPasswordController,
                      enabled: !_isUpdatingPassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your current password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'New password',
                      hintText: 'Enter new password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: _newPasswordController,
                      enabled: !_isUpdatingPassword,
                      helperText: 'Minimum 6 characters',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a new password';
                        }
                        if (value.length < 6) {
                          return 'New password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'Update password',
                      backgroundColor: AppTheme.darkCharcoal,
                      textColor: Colors.white,
                      isLoading: _isUpdatingPassword,
                      onPressed: _updatePassword,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            CustomButton(
              text: 'Test Crashlytics Error',
              backgroundColor: AppTheme.dangerBg,
              textColor: AppTheme.dangerRed,
              icon: Icons.bug_report_outlined,
              onPressed: () {
                FirebaseCrashlytics.instance.log('Testing Crashlytics from Profile screen');
                FirebaseCrashlytics.instance.crash();
              },
            ),
            const SizedBox(height: 12),

            CustomButton(
              text: 'Log out of account',
              backgroundColor: AppTheme.surface,
              textColor: AppTheme.dangerRed,
              icon: Icons.logout,
              hasBorder: true,
              onPressed: () async {
                await _authRepository.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}