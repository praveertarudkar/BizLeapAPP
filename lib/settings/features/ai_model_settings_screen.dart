import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/glass_card.dart';
import '../../core/theme/app_colors.dart';

class AiModelSettingsScreen extends StatefulWidget {
  const AiModelSettingsScreen({super.key});

  @override
  State<AiModelSettingsScreen> createState() => _AiModelSettingsScreenState();
}

class _AiModelSettingsScreenState extends State<AiModelSettingsScreen> {
  String selectedModel = '1.5 Flash';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gemini AI Model', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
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
                  RadioListTile<String>(
                    title: const Text('Gemini 1.5 Flash', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Optimized for speed and efficiency', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    value: '1.5 Flash',
                    groupValue: selectedModel,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => selectedModel = val!),
                  ),
                  const Divider(color: Colors.white10, height: 1),
                  RadioListTile<String>(
                    title: const Text('Gemini 1.5 Pro', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Advanced reasoning and complex tasks', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    value: '1.5 Pro',
                    groupValue: selectedModel,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => selectedModel = val!),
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
