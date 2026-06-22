import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/glass_card.dart';
import '../../core/theme/app_colors.dart';
import '../../services/biometric_service.dart';

class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends ConsumerState<SecuritySettingsScreen> {
  bool twoFactorAuth = false;
  bool appLock = false;
  bool isBiometricSupported = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final service = ref.read(biometricServiceProvider);
    final supported = await service.isBiometricAvailable();
    final enabled = await service.isBiometricEnabled();
    if (mounted) {
      setState(() {
        isBiometricSupported = supported;
        appLock = enabled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Password & Security', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrow_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  _buildPasswordField('Current Password'),
                  const SizedBox(height: 16),
                  _buildPasswordField('New Password'),
                  const SizedBox(height: 16),
                  _buildPasswordField('Confirm New Password'),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Password updated securely!')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Update Password', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            GlassCard(
              padding: const EdgeInsets.all(8),
              child: SwitchListTile(
                title: const Text('Two-Factor Authentication (2FA)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Adds an extra layer of security', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                value: twoFactorAuth,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => twoFactorAuth = val),
              ),
            ),
            if (isBiometricSupported) ...[
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.all(8),
                child: SwitchListTile(
                  title: const Text('App Lock (Biometrics)', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Require Fingerprint/Face ID when opening the app', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                  value: appLock,
                  activeColor: AppColors.primary,
                  onChanged: (val) async {
                    setState(() => appLock = val);
                    await ref.read(biometricServiceProvider).enableBiometric(val);
                  },
                  secondary: const Icon(LucideIcons.scan_face, color: AppColors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField(String label) {
    return TextField(
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(LucideIcons.lock, color: AppColors.textDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}
