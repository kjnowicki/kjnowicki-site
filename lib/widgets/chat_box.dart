import 'dart:async';
import 'package:flutter/material.dart';
import '../data/mock_site_data.dart';
import '../models/site_models.dart';
import '../services/chat_api_service.dart';
import '../theme/app_theme.dart';
import 'stroked_text.dart';
import 'subpage_link_tooltip.dart';

/// Interactive chat box shown on the Home page:
/// - Suggests predefined queries dynamically as the user types (no AI)
/// - On submit: triggers a top-expand of the chat panel (while keeping the
///   bottom navigation hub visible) and streams a response from ChatApiService
/// - Includes a clear Collapse button in expanded mode
/// - Renders clickable subpage links (`projects/...`, `articles/...`, etc.)
///   that open a preview tooltip with page description + "Open in new page" button
class ChatBox extends StatefulWidget {
  const ChatBox({
    super.key,
    required this.isExpanded,
    required this.onExpandedChanged,
    this.apiService,
  });

  final bool isExpanded;
  final ValueChanged<bool> onExpandedChanged;
  final ChatApiService? apiService;

  @override
  State<ChatBox> createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  late final ChatApiService _apiService;
  late final bool _ownsApiService;
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];
  List<PredefinedQuery> _suggestions =
      MockSiteData.suggestQueries('');
  StreamSubscription<ChatResponseResult>? _streamSub;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? ChatApiService();
    _inputController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    SubpageLinkTooltip.dismiss();
    _streamSub?.cancel();
    _inputController.removeListener(_onInputChanged);
    _inputController.dispose();
    _inputFocus.dispose();
    _scrollController.dispose();
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  void _onInputChanged() {
    setState(() {
      _suggestions = MockSiteData.suggestQueries(_inputController.text);
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _submitQuery(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return;

    SubpageLinkTooltip.dismiss();
    await _streamSub?.cancel();

    final now = DateTime.now();
    final userMsg = ChatMessage(
      id: 'u-${now.microsecondsSinceEpoch}',
      isUser: true,
      text: query,
      timestamp: now,
    );
    final botId = 'b-${now.microsecondsSinceEpoch + 1}';
    final placeholderBot = ChatMessage(
      id: botId,
      isUser: false,
      text: '',
      timestamp: now,
      isStreaming: true,
    );

    _inputController.clear();
    setState(() {
      _messages.add(userMsg);
      _messages.add(placeholderBot);
      _isLoading = true;
    });

    // Trigger top expand on submit
    if (!widget.isExpanded) {
      widget.onExpandedChanged(true);
    }
    _scrollToBottom();

    _streamSub = _apiService.streamResponse(query).listen(
      (chunk) {
        if (!mounted) return;
        final idx = _messages.indexWhere((m) => m.id == botId);
        if (idx != -1) {
          setState(() {
            _messages[idx] = _messages[idx].copyWith(
              text: chunk.text,
              isStreaming: true,
              sourceLabel: chunk.fromExternalApi ? 'API' : 'Mock KB',
            );
          });
          _scrollToBottom();
        }
      },
      onDone: () {
        if (!mounted) return;
        final idx = _messages.indexWhere((m) => m.id == botId);
        setState(() {
          if (idx != -1) {
            _messages[idx] = _messages[idx].copyWith(isStreaming: false);
          }
          _isLoading = false;
        });
      },
      onError: (_) {
        if (!mounted) return;
        final idx = _messages.indexWhere((m) => m.id == botId);
        setState(() {
          if (idx != -1) {
            _messages[idx] = _messages[idx].copyWith(
              text: 'Unable to reach the knowledge endpoint right now. Please try again.',
              isStreaming: false,
            );
          }
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.isExpanded ? _buildExpandedChat() : _buildCompactChat();
  }

  /// Compact Home state matching the concept drawing:
  /// Rounded input bar with `>` prompt + attached `Suggestions` panel below.
  Widget _buildCompactChat() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_messages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => widget.onExpandedChanged(true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    backgroundColor: AppColors.surface.withValues(alpha: 0.9),
                    side: const BorderSide(color: AppColors.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 18),
                  label: Text(
                    'Expand conversation (${_messages.length ~/ 2})',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ),

          // Input pill bar
          _buildInputBar(isExpanded: false),

          // Attached Suggestions box
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.88),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(14),
              ),
              border: const Border(
                left: BorderSide(color: AppColors.borderBright, width: 1.2),
                right: BorderSide(color: AppColors.borderBright, width: 1.2),
                bottom: BorderSide(color: AppColors.borderBright, width: 1.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    children: [
                      const Text(
                        'Suggestions',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const Spacer(),
                      if (_inputController.text.trim().isNotEmpty)
                        Text(
                          '${_suggestions.length} matched',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderSubtle),
                if (_suggestions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Press Enter to ask "${_inputController.text.trim()}" directly.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final item in _suggestions)
                          _SuggestionRow(
                            question: item.question,
                            onTap: () => _submitQuery(item.question),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Expanded state (requirement 3b):
  /// Expands toward the top of the viewport, keeps a clear Collapse button,
  /// displays responses with clickable subpage preview links, and still lets
  /// the user type with filtered query suggestions.
  Widget _buildExpandedChat() {
    final showTypingSuggestions =
        _inputController.text.trim().isNotEmpty && _suggestions.isNotEmpty;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 780),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderBright, width: 1.3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.65),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            // Expanded header with Collapse button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.borderSubtle),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.terminal_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Ask Krzysztof — Knowledge Base',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      _apiService.hasExternalEndpoint
                          ? 'External API'
                          : 'Mock API',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      SubpageLinkTooltip.dismiss();
                      widget.onExpandedChanged(false);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderBright),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      'Collapse',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            // Message feed
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(18),
                itemCount: _messages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  return _ChatBubble(message: _messages[index]);
                },
              ),
            ),

            // Live query suggestions bar while typing in expanded mode
            if (showTypingSuggestions)
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(
                    top: BorderSide(color: AppColors.borderSubtle),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in _suggestions.take(3))
                      _SuggestionRow(
                        question: item.question,
                        compact: true,
                        onTap: () => _submitQuery(item.question),
                      ),
                  ],
                ),
              ),

            // Bottom input bar inside expanded panel
            Padding(
              padding: const EdgeInsets.all(12),
              child: _buildInputBar(isExpanded: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar({required bool isExpanded}) {
    return Container(
      decoration: BoxDecoration(
        color: isExpanded
            ? AppColors.background
            : AppColors.surfaceElevated.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.borderBright,
          width: 1.4,
        ),
        boxShadow: isExpanded
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.chevron_right_rounded,
            size: 24,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: _inputController,
              focusNode: _inputFocus,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
              cursorColor: AppColors.textPrimary,
              textInputAction: TextInputAction.send,
              onSubmitted: _submitQuery,
              decoration: InputDecoration(
                hintText: isExpanded
                    ? 'Ask another question or type to filter suggestions...'
                    : 'Hi! Ask anything about me or my work :)',
                hintStyle: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (_isLoading)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.textSecondary,
              ),
            )
          else
            IconButton(
              tooltip: 'Submit query',
              onPressed: () => _submitQuery(_inputController.text),
              icon: const Icon(
                Icons.arrow_upward_rounded,
                size: 20,
                color: AppColors.textPrimary,
              ),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.borderSubtle),
                padding: const EdgeInsets.all(8),
              ),
            ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatefulWidget {
  const _SuggestionRow({
    required this.question,
    required this.onTap,
    this.compact = false,
  });

  final String question;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<_SuggestionRow> createState() => _SuggestionRowState();
}

class _SuggestionRowState extends State<_SuggestionRow> {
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
          duration: const Duration(milliseconds: 140),
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: widget.compact ? 9 : 13,
          ),
          color: _hovered
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.transparent,
          child: Row(
            children: [
              Icon(
                Icons.chevron_right_rounded,
                size: widget.compact ? 18 : 20,
                color: _hovered
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.question,
                  style: TextStyle(
                    fontSize: widget.compact ? 14 : 16,
                    color: _hovered
                        ? AppColors.textPrimary
                        : AppColors.textPrimary.withValues(alpha: 0.92),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isUser
                ? AppColors.surfaceElevated
                : AppColors.background.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isUser ? AppColors.borderBright : AppColors.borderSubtle,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isUser)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Krzysztof Bot',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      if (message.sourceLabel != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '• ${message.sourceLabel}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (message.text.isEmpty && message.isStreaming)
                const Text(
                  'Writing response...',
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textMuted,
                  ),
                )
              else
                _RichResponseText(
                  text: message.text,
                  isStreaming: message.isStreaming,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Parses markdown subpage links `[Label](projects/foo)` as well as raw
/// subpage paths `projects/foo` or `articles/bar` into interactive chips that
/// trigger [SubpageLinkTooltip] instead of navigating immediately.
class _RichResponseText extends StatelessWidget {
  const _RichResponseText({
    required this.text,
    required this.isStreaming,
  });

  final String text;
  final bool isStreaming;

  static final RegExp _tokenRegex = RegExp(
    r'\[([^\]]+)\]\((/?(?:projects|articles|career|about|history|blog)(?:/[a-zA-Z0-9_-]+)?)\)'
    r'|(?<!\()(?<!/)\b((?:projects|articles)/[a-zA-Z0-9_-]+)\b',
  );

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var lastIndex = 0;

    for (final match in _tokenRegex.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, match.start)));
      }

      final markdownLabel = match.group(1);
      final markdownPath = match.group(2);
      final rawPath = match.group(3);

      final path = (markdownPath ?? rawPath ?? '').trim();
      final label = (markdownLabel ?? path).trim();

      final preview = MockSiteData.findSubpagePreview(path) ??
          SubpagePreview(
            path: path,
            title: label,
            description: 'Explore this section of Krzysztof Nowicki\'s site.',
            section: SiteSectionStyle.fromLocation('/$path'),
          );

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _InlineSubpageChip(
            label: label,
            preview: preview,
          ),
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }

    if (isStreaming) {
      spans.add(
        const TextSpan(
          text: ' ▍',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 15,
          height: 1.55,
          color: AppColors.textPrimary,
        ),
        children: spans,
      ),
    );
  }
}

class _InlineSubpageChip extends StatefulWidget {
  const _InlineSubpageChip({
    required this.label,
    required this.preview,
  });

  final String label;
  final SubpagePreview preview;

  @override
  State<_InlineSubpageChip> createState() => _InlineSubpageChipState();
}

class _InlineSubpageChipState extends State<_InlineSubpageChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final section = widget.preview.section;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (details) {
          SubpageLinkTooltip.show(
            context: context,
            preview: widget.preview,
            globalPosition: details.globalPosition,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _hovered
                ? Color.lerp(section.fillColor, section.borderColor, 0.3)
                : section.fillColor,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: _hovered ? Colors.white : section.borderColor,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StrokedText(
                widget.label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.info_outline_rounded,
                size: 13,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
