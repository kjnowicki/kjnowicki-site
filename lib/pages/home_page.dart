import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/site_content_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_box.dart';
import '../widgets/links_modal.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _chatExpanded = false;
  final GlobalKey _chatBoxKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final profile = SiteContentScope.of(context).profile;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = screenWidth < 600 ? 16.0 : 32.0;

    return Padding(
      // Reserve bottom space so the persistent bottom nav hub always stays visible
      padding: EdgeInsets.fromLTRB(horizontalPad, 20, horizontalPad, 88),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final chatWidget = ChatBox(
            key: _chatBoxKey,
            isExpanded: _chatExpanded,
            onExpandedChanged: (expanded) {
              setState(() => _chatExpanded = expanded);
            },
          );

          return Column(
            mainAxisAlignment: _chatExpanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              // Hero header smoothly collapses when chat expands upward
              AnimatedSize(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                alignment: Alignment.topCenter,
                child: _chatExpanded
                    ? const SizedBox.shrink()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            profile.ownerName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.3,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            profile.ownerTagline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              _HomeActionButton(
                                icon: Icons.grid_view_rounded,
                                label: 'LINKS',
                                onTap: () => LinksModal.show(context),
                              ),
                              _HomeActionButton(
                                icon: Icons.history_edu_rounded,
                                label: 'HISTORY',
                                onTap: () => context.go('/history'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
              ),

              // Chat box expands to fill the available vertical area above the bottom button
              if (_chatExpanded)
                Expanded(
                  child: Center(child: chatWidget),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Center(child: chatWidget),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeActionButton extends StatefulWidget {
  const _HomeActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_HomeActionButton> createState() => _HomeActionButtonState();
}

class _HomeActionButtonState extends State<_HomeActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 176,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.surfaceElevated
                : AppColors.background.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? Colors.white.withValues(alpha: 0.9)
                  : AppColors.borderBright,
              width: 1.3,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.08),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 19,
                color: AppColors.textPrimary,
              ),
              Expanded(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 19),
            ],
          ),
        ),
      ),
    );
  }
}
