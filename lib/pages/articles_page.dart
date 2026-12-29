import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/links_modal.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class ArticlesPage extends StatelessWidget {
  const ArticlesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final articlesData = SiteContentScope.of(context).articlesData;

    return SectionPageFrame(
      section: SiteSection.articles,
      title: articlesData.title,
      subtitle: articlesData.subtitle,
      children: [
        if (articlesData.articles.isEmpty)
          EmptySectionCard(
            section: SiteSection.articles,
            title: 'Writing in progress',
            message: articlesData.emptyMessage,
            actions: [
              OutlinedButton.icon(
                onPressed: () => context.go('/history'),
                icon: const Icon(Icons.history_edu_rounded, size: 17),
                label: const Text('Recent Updates'),
              ),
              OutlinedButton.icon(
                onPressed: () => LinksModal.show(context),
                icon: const Icon(Icons.public_rounded, size: 17),
                label: const Text('External Links'),
              ),
            ],
          )
        else
          for (final article in articlesData.articles)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _ArticleCard(
                article: article,
                onOpen: () => context.go(article.routePath),
              ),
            ),
      ],
    );
  }
}

class _ArticleCard extends StatefulWidget {
  const _ArticleCard({
    required this.article,
    required this.onOpen,
  });

  final ArticleItem article;
  final VoidCallback onOpen;

  @override
  State<_ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<_ArticleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.article;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onOpen,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.surfaceElevated.withValues(alpha: 0.92)
                : AppColors.surface.withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hovered
                  ? AppColors.greenBorder
                  : AppColors.greenBorder.withValues(alpha: 0.45),
              width: _hovered ? 1.6 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              if (_hovered)
                BoxShadow(
                  color: AppColors.greenGlow.withValues(alpha: 0.25),
                  blurRadius: 20,
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.greenDark,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.greenBorder),
                    ),
                    child: StrokedText(
                      a.publishedDate,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    a.readTime,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                a.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                a.summary,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.55,
                  color: AppColors.textSecondary,
                ),
              ),
              if (a.tags.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in a.tags)
                      SectionColorChip(
                        label: tag,
                        section: SiteSection.articles,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Read article',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: _hovered
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: _hovered
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
