import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../core/theme/app_colors.dart';

class CommandPaletteOverlay extends StatefulWidget {
  const CommandPaletteOverlay({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Command Palette',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return const CommandPaletteOverlay();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOutBack))
                .animate(anim1),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<CommandPaletteOverlay> createState() => _CommandPaletteOverlayState();
}

class _CommandPaletteOverlayState extends State<CommandPaletteOverlay> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final List<Map<String, dynamic>> _allCommands = [
    {'title': 'Generate Image', 'subtitle': 'AI Graphic Designer', 'icon': LucideIcons.image, 'route': '/graphic-designer'},
    {'title': 'Create Campaign', 'subtitle': 'Social Automation', 'icon': LucideIcons.share_2, 'route': '/social'},
    {'title': 'Analyze SEO', 'subtitle': 'SEO Center', 'icon': LucideIcons.search, 'route': '/seo'},
    {'title': 'Add New Lead', 'subtitle': 'CRM', 'icon': LucideIcons.user_plus, 'route': '/crm'},
    {'title': 'Change Theme', 'subtitle': 'Preferences', 'icon': LucideIcons.sun, 'route': null},
  ];

  List<Map<String, dynamic>> _filteredCommands = [];

  @override
  void initState() {
    super.initState();
    _filteredCommands = _allCommands;
    _searchController.addListener(_filterCommands);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _filterCommands() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCommands = _allCommands.where((cmd) {
        return cmd['title'].toString().toLowerCase().contains(query) ||
               cmd['subtitle'].toString().toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: 600,
          margin: const EdgeInsets.only(bottom: 200), // Push towards top
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0A0A0A).withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.black12,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 40,
                      spreadRadius: -10,
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Search Input
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(LucideIcons.search, color: isDark ? Colors.white54 : Colors.black54, size: 24),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _focusNode,
                              style: TextStyle(
                                fontSize: 22,
                                color: isDark ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                              cursorColor: AppColors.primary,
                              decoration: InputDecoration(
                                hintText: 'Search commands or ask AI...',
                                hintStyle: TextStyle(
                                  color: isDark ? Colors.white24 : Colors.black26,
                                  fontSize: 22,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white10 : Colors.black12,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ESC',
                              style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    Divider(height: 1, color: isDark ? Colors.white10 : Colors.black12),

                    // Command List
                    if (_filteredCommands.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(
                          'No results found for "${_searchController.text}"',
                          style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 16),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          itemCount: _filteredCommands.length,
                          itemBuilder: (context, index) {
                            final cmd = _filteredCommands[index];
                            return _CommandItem(
                              title: cmd['title'],
                              subtitle: cmd['subtitle'],
                              icon: cmd['icon'],
                              isDark: isDark,
                              onTap: () {
                                Navigator.pop(context);
                                // Here we would route to cmd['route'] if not null
                                // if (cmd['route'] != null) context.go(cmd['route']);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CommandItem extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  const _CommandItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_CommandItem> createState() => _CommandItemState();
}

class _CommandItemState extends State<_CommandItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _isHovered 
                ? (widget.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: widget.isDark ? Colors.white70 : Colors.black87, size: 20),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: widget.isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        color: widget.isDark ? Colors.white54 : Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isHovered)
                Icon(LucideIcons.arrow_right, color: widget.isDark ? Colors.white54 : Colors.black54, size: 16)
                    .animate().fadeIn().slideX(begin: -0.2),
            ],
          ),
        ),
      ),
    );
  }
}
