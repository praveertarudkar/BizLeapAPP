import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/glass_card.dart';
import '../../core/theme/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool emailAlerts = true;
  bool pushNotifications = true;
  bool marketingUpdates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Notifications', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrow_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            GlassCard(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Email Alerts', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Receive important alerts via email', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    value: emailAlerts,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => emailAlerts = val),
                  ),
                  const Divider(color: Colors.white10, height: 1),
                  SwitchListTile(
                    title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Instant updates on your devices', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    value: pushNotifications,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => pushNotifications = val),
                  ),
                  const Divider(color: Colors.white10, height: 1),
                  SwitchListTile(
                    title: const Text('Marketing Updates', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('New features, promotions, and news', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    value: marketingUpdates,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => marketingUpdates = val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
