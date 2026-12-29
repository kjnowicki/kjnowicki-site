import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/markdown_content.dart';
import '../widgets/section_page_frame.dart';

class ArticleDetailPage extends StatelessWidget {
  const ArticleDetailPage({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  Widget build(BuildContext context) {
    final article = SiteContentScope.of(context).findArticleBySlug(slug);

    if (article == null) {
      return SectionPageFrame(
        section: SiteSection.articles,
        title: 'Article not found',
        subtitle: 'No article matches "articles/$slug".',
        children: [
          OutlinedButton.icon(
            onPressed: () => context.go('/articles'),
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Back to Articles'),
          ),
        ],
      );
    }

    return SectionPageFrame(
      section: SiteSection.articles,
      maxWidth: 820,
      leadingAction: TextButton.icon(
        onPressed: () => context.go('/articles'),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: EdgeInsets.zero,
        ),
        icon: const Icon(Icons.arrow_back_rounded, size: 18),
        label: const Text('All Articles'),
      ),
      title: article.title,
      subtitle: '${article.publishedDate}  •  ${article.readTime}',
      children: [
        if (article.tags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in article.tags)
                SectionColorChip(
                  label: tag,
                  section: SiteSection.articles,
                ),
            ],
          ),
          const SizedBox(height: 22),
        ],
        ThemedContentCard(
          section: SiteSection.articles,
          child: Text(
            article.summary,
            style: const TextStyle(
              fontSize: 16,
              height: 1.65,
              fontStyle: FontStyle.italic,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (article.markdownBody != null &&
            article.markdownBody!.trim().isNotEmpty)
          ThemedContentCard(
            section: SiteSection.articles,
            child: MarkdownContent(
              markdown: article.markdownBody!,
              section: SiteSection.articles,
            ),
          ),
        for (final section in article.sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: ThemedContentCard(
              section: SiteSection.articles,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.heading,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    section.body,
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.7,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
