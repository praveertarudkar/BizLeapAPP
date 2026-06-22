import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../widgets/glass_card.dart';
import '../widgets/main_sidebar.dart';
import '../widgets/responsive_layout.dart';
import '../core/theme/app_colors.dart';
import '../core/motion/motion_constants.dart';
import 'chatbot_controller.dart';
import '../widgets/premium_button.dart';

class ChatbotBuilderScreen extends ConsumerStatefulWidget {
  const ChatbotBuilderScreen({super.key});

  @override
  ConsumerState<ChatbotBuilderScreen> createState() => _ChatbotBuilderScreenState();
}

class _ChatbotBuilderScreenState extends ConsumerState<ChatbotBuilderScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _personaController = TextEditingController();
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedBotId;

  @override
  void dispose() {
    _nameController.dispose();
    _personaController.dispose();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatbotProvider);
    bool isMobile = ResponsiveLayout.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/');
      },
      child: Scaffold(
        appBar: isMobile ? AppBar(
          title: const Text('Agent Factory', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          leading: IconButton(
            icon: const Icon(LucideIcons.arrow_left),
            onPressed: () => context.go('/'),
          ),
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(LucideIcons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],
        ) : null,
        drawer: isMobile ? const Drawer(child: MainSidebar()) : null,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMobile) Animate(child: const MainSidebar())
                .fadeIn(duration: MotionConstants.slow)
                .slideX(begin: -0.05, curve: MotionConstants.premiumCurve),
            
            // Inner Sidebar (Bot List)
            if (!isMobile)
              Container(
                width: 300,
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: PremiumButton(
                        width: double.infinity,
                        onPressed: () => setState(() => _selectedBotId = null),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.plus, size: 18),
                            SizedBox(width: 8),
                            Text('New Agent'),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: state.bots.length,
                        itemBuilder: (context, index) {
                          final bot = state.bots[index];
                          final botId = bot['id'].toString();
                          final isSelected = _selectedBotId == botId;
                          return InkWell(
                            onTap: () => setState(() => _selectedBotId = botId),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isSelected ? AppColors.primary.withValues(alpha: 0.3) : Colors.transparent),
                              ),
                              child: Row(
                                children: [
                                  Icon(LucideIcons.bot, size: 20, color: isSelected ? AppColors.primary : AppColors.textDim),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      bot['bot_name'] ?? 'Agent',
                                      style: TextStyle(
                                        color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            // Main Content Area
            Expanded(
              child: _selectedBotId == null 
                ? _buildArchitectForm(state)
                : _buildChatInterface(state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArchitectForm(ChatbotState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI Agent Builder', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
              const SizedBox(height: 8),
              const Text('Architect custom neural personas for automated customer success.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 40),
              GlassCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('AGENT BLUEPRINT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary, letterSpacing: 1.5)),
                    const SizedBox(height: 24),
                    _buildTextField('AGENT NAME', 'e.g. Sales Expert Pro', _nameController, LucideIcons.bot),
                    const SizedBox(height: 20),
                    _buildTextField('NEURAL PERSONA', 'Describe how this AI should behave...', _personaController, LucideIcons.brain_circuit, maxLines: 4),
                    const SizedBox(height: 32),
                    PremiumButton(
                      onPressed: state.isLoading ? null : () async {
                        await ref.read(chatbotProvider.notifier).createBot(_nameController.text, _personaController.text);
                        _nameController.clear();
                        _personaController.clear();
                      },
                      isLoading: state.isLoading,
                      width: double.infinity,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.zap, size: 18),
                          SizedBox(width: 12),
                          Text('INITIALIZE AGENT'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatInterface(ChatbotState state) {
    final bot = state.bots.firstWhere((b) => b['id'].toString() == _selectedBotId, orElse: () => {});
    final messages = state.messages.where((m) => m['chatbot_id'] == _selectedBotId).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Chat Header
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(LucideIcons.bot, size: 24, color: AppColors.primary),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bot['bot_name'] ?? 'Agent', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        const Text('Online', style: TextStyle(color: AppColors.textDim, fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Messages Area
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(24),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              final isUser = msg['role'] == 'user';
              return Animate(
                child: Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.5),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isUser 
                        ? AppColors.primary 
                        : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
                      borderRadius: BorderRadius.circular(20).copyWith(
                        bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(20),
                        bottomLeft: !isUser ? const Radius.circular(0) : const Radius.circular(20),
                      ),
                    ),
                    child: Text(
                      msg['content'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : (isDark ? Colors.white : Colors.black87),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ).fadeIn().slideY(begin: 0.1);
            },
          ),
        ),

        // Input Area
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surface : Colors.white,
            border: Border(top: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  onSubmitted: (_) => _sendMessage(),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'Message ${bot['bot_name']}...',
                    hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.3)),
                    filled: true,
                    fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              PremiumButton(
                onPressed: _sendMessage,
                width: 60,
                height: 60,
                child: const Icon(LucideIcons.send, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _sendMessage() {
    if (_chatController.text.isNotEmpty && _selectedBotId != null) {
      ref.read(chatbotProvider.notifier).sendMessage(_selectedBotId!, _chatController.text);
      _chatController.clear();
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      Future.delayed(const Duration(milliseconds: 1500), _scrollToBottom); // Scroll again after AI replies
    }
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textDim, letterSpacing: 1.0)),
        const SizedBox(height: 10),
        TextField(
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
        ),
      ],
    );
  }
}
