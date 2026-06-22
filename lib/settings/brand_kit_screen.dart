import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../widgets/glass_card.dart';
import '../widgets/premium_button.dart';
import '../core/theme/app_colors.dart';

class BrandKitScreen extends StatefulWidget {
  const BrandKitScreen({super.key});

  @override
  State<BrandKitScreen> createState() => _BrandKitScreenState();
}

class _BrandKitScreenState extends State<BrandKitScreen> {
  final TextEditingController _brandNameController = TextEditingController();
  final TextEditingController _toneController = TextEditingController();
  Color _selectedColor = AppColors.primary;

  final List<Color> _brandColors = [
    AppColors.primary,
    Colors.deepPurple,
    Colors.blueAccent,
    Colors.teal,
    Colors.orangeAccent,
    Colors.pinkAccent,
  ];

  @override
  void dispose() {
    _brandNameController.dispose();
    _toneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Brand Kit', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrow_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Brand Kit', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
            const SizedBox(height: 8),
            const Text('Define your brand identity to personalize all AI generated content and websites.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 40),
            
            GlassCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('BRAND DETAILS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
                  const SizedBox(height: 24),
                  
                  _buildLabel('Company / Brand Name'),
                  const SizedBox(height: 10),
                  _buildTextField(_brandNameController, 'e.g. BizLeap Innovations', LucideIcons.building),
                  
                  const SizedBox(height: 24),
                  _buildLabel('Brand Tone of Voice'),
                  const SizedBox(height: 10),
                  _buildTextField(_toneController, 'e.g. Professional, friendly, and innovative...', LucideIcons.mic, maxLines: 3),
                  
                  const SizedBox(height: 32),
                  const Text('PRIMARY BRAND COLOR', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: _brandColors.map((color) => _buildColorOption(color)).toList(),
                  ),
                  
                  const SizedBox(height: 40),
                  PremiumButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Brand Kit updated successfully! (Mock)'), backgroundColor: AppColors.success),
                      );
                      context.pop();
                    },
                    width: double.infinity,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.save, size: 18),
                        SizedBox(width: 8),
                        Text('SAVE BRAND KIT'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDim));
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {int maxLines = 1}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.3)),
        prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1)),
        contentPadding: const EdgeInsets.all(18),
      ),
    );
  }

  Widget _buildColorOption(Color color) {
    bool isSelected = _selectedColor == color;
    return GestureDetector(
      onTap: () => setState(() => _selectedColor = color),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
          boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 12, spreadRadius: 2)] : null,
        ),
        child: isSelected ? const Icon(LucideIcons.check, color: Colors.white, size: 20) : null,
      ),
    );
  }
}
