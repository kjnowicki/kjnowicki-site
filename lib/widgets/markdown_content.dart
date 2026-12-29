import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';

/// Lightweight, zero-dependency Markdown renderer styled for the dark-ambient
/// portfolio theme. Supports headings (`#`/`##`/`###`), bullet and numbered
/// lists, blockquotes, fenced code blocks, and inline `**bold**`, `` `code` ``,
/// and external `[label](https://...)` links.
class MarkdownContent extends StatelessWidget {
  const MarkdownContent({
    super.key,
    required this.markdown,
    required this.section,
  });

  final String markdown;
  final SiteSection section;

  @override
  Widget build(BuildContext context) {
    final blocks = _parseBlocks(markdown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          _buildBlock(blocks[i]),
          if (i < blocks.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildBlock(_MdBlock block) {
    switch (block.type) {
      case _MdBlockType.heading1:
        return Text(
          block.text,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        );
      case _MdBlockType.heading2:
        return Text(
          block.text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        );
      case _MdBlockType.heading3:
        return Text(
          block.text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        );
      case _MdBlockType.paragraph:
        return _InlineMarkdownText(
          text: block.text,
          accentColor: section.borderColor,
        );
      case _MdBlockType.bulletList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in block.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: section.borderColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _InlineMarkdownText(
                        text: item,
                        accentColor: section.borderColor,
                        baseColor: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case _MdBlockType.codeBlock:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: SelectableText(
            block.text,
            style: const TextStyle(
              fontSize: 13.5,
              fontFamily: 'monospace',
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        );
      case _MdBlockType.blockquote:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: section.fillColor.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(color: section.borderColor, width: 3),
            ),
          ),
          child: _InlineMarkdownText(
            text: block.text,
            accentColor: section.borderColor,
            italic: true,
          ),
        );
    }
  }

  static List<_MdBlock> _parseBlocks(String raw) {
    final lines = raw.replaceAll('\r\n', '\n').split('\n');
    final blocks = <_MdBlock>[];
    final paragraphBuffer = <String>[];
    final listBuffer = <String>[];
    var inCodeBlock = false;
    final codeBuffer = <String>[];

    void flushParagraph() {
      if (paragraphBuffer.isNotEmpty) {
        blocks.add(
          _MdBlock(
            type: _MdBlockType.paragraph,
            text: paragraphBuffer.join(' ').trim(),
          ),
        );
        paragraphBuffer.clear();
      }
    }

    void flushList() {
      if (listBuffer.isNotEmpty) {
        blocks.add(
          _MdBlock(
            type: _MdBlockType.bulletList,
            items: List<String>.from(listBuffer),
          ),
        );
        listBuffer.clear();
      }
    }

    for (final line in lines) {
      final trimmed = line.trim();

      if (trimmed.startsWith('```')) {
        flushParagraph();
        flushList();
        if (inCodeBlock) {
          blocks.add(
            _MdBlock(
              type: _MdBlockType.codeBlock,
              text: codeBuffer.join('\n'),
            ),
          );
          codeBuffer.clear();
          inCodeBlock = false;
        } else {
          inCodeBlock = true;
        }
        continue;
      }

      if (inCodeBlock) {
        codeBuffer.add(line);
        continue;
      }

      if (trimmed.isEmpty) {
        flushParagraph();
        flushList();
        continue;
      }

      if (trimmed.startsWith('### ')) {
        flushParagraph();
        flushList();
        blocks.add(
          _MdBlock(
            type: _MdBlockType.heading3,
            text: trimmed.substring(4).trim(),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('## ')) {
        flushParagraph();
        flushList();
        blocks.add(
          _MdBlock(
            type: _MdBlockType.heading2,
            text: trimmed.substring(3).trim(),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('# ')) {
        flushParagraph();
        flushList();
        blocks.add(
          _MdBlock(
            type: _MdBlockType.heading1,
            text: trimmed.substring(2).trim(),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('> ')) {
        flushParagraph();
        flushList();
        blocks.add(
          _MdBlock(
            type: _MdBlockType.blockquote,
            text: trimmed.substring(2).trim(),
          ),
        );
        continue;
      }

      final bulletMatch = RegExp(r'^(?:[-*+]|\d+\.)\s+(.*)$').firstMatch(trimmed);
      if (bulletMatch != null) {
        flushParagraph();
        listBuffer.add(bulletMatch.group(1)!.trim());
        continue;
      }

      flushList();
      paragraphBuffer.add(trimmed);
    }

    if (inCodeBlock && codeBuffer.isNotEmpty) {
      blocks.add(
        _MdBlock(type: _MdBlockType.codeBlock, text: codeBuffer.join('\n')),
      );
    }
    flushParagraph();
    flushList();
    return blocks;
  }
}

enum _MdBlockType {
  heading1,
  heading2,
  heading3,
  paragraph,
  bulletList,
  codeBlock,
  blockquote,
}

class _MdBlock {
  const _MdBlock({
    required this.type,
    this.text = '',
    this.items = const [],
  });

  final _MdBlockType type;
  final String text;
  final List<String> items;
}

class _InlineMarkdownText extends StatefulWidget {
  const _InlineMarkdownText({
    required this.text,
    required this.accentColor,
    this.baseColor = AppColors.textSecondary,
    this.italic = false,
  });

  final String text;
  final Color accentColor;
  final Color baseColor;
  final bool italic;

  @override
  State<_InlineMarkdownText> createState() => _InlineMarkdownTextState();
}

class _InlineMarkdownTextState extends State<_InlineMarkdownText> {
  final List<TapGestureRecognizer> _recognizers = [];

  static final RegExp _inlineRegex = RegExp(
    r'\*\*([^*]+)\*\*|`([^`]+)`|\[([^\]]+)\]\((https?://[^)\s]+)\)',
  );

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in _inlineRegex.allMatches(widget.text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: widget.text.substring(cursor, match.start)));
      }

      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        );
      } else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: ' ${match.group(2)} ',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13.5,
              color: AppColors.textPrimary,
              backgroundColor: AppColors.surfaceElevated,
            ),
          ),
        );
      } else if (match.group(3) != null && match.group(4) != null) {
        final url = match.group(4)!;
        final recognizer = TapGestureRecognizer()
          ..onTap = () {
            final uri = Uri.tryParse(url);
            if (uri != null) {
              launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
                webOnlyWindowName: '_blank',
              );
            }
          };
        _recognizers.add(recognizer);
        spans.add(
          TextSpan(
            text: match.group(3),
            recognizer: recognizer,
            style: TextStyle(
              color: AppColors.textPrimary,
              decoration: TextDecoration.underline,
              decorationColor: widget.accentColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }

      cursor = match.end;
    }

    if (cursor < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(cursor)));
    }

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 15,
          height: 1.65,
          fontStyle: widget.italic ? FontStyle.italic : FontStyle.normal,
          color: widget.baseColor,
        ),
        children: spans,
      ),
    );
  }
}
