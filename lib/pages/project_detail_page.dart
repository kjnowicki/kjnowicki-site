import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/markdown_content.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class ProjectDetailPage extends StatelessWidget {
  const ProjectDetailPage({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  Widget build(BuildContext context) {
    final project = SiteContentScope.of(context).findProjectBySlug(slug);

    if (project == null) {
      return SectionPageFrame(
        section: SiteSection.projects,
        title: 'Project not found',
        subtitle: 'No project matches "projects/$slug".',
        children: [
          OutlinedButton.icon(
            onPressed: () => context.go('/projects'),
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Back to Projects'),
          ),
        ],
      );
    }

    return SectionPageFrame(
      section: SiteSection.projects,
      leadingAction: TextButton.icon(
        onPressed: () => context.go('/projects'),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: EdgeInsets.zero,
        ),
        icon: const Icon(Icons.arrow_back_rounded, size: 18),
        label: const Text('All Projects'),
      ),
      title: project.title,
      subtitle: project.shortDescription,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SectionColorChip(
              label: project.status,
              section: SiteSection.projects,
            ),
            SectionColorChip(
              label: project.year,
              section: SiteSection.projects,
            ),
            if (project.repoUrl != null)
              _ProjectExternalButton(
                label: 'View Repository',
                icon: Icons.code_rounded,
                url: project.repoUrl!,
              ),
            if (project.liveUrl != null)
              _ProjectExternalButton(
                label: 'Live Site',
                icon: Icons.public_rounded,
                url: project.liveUrl!,
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (project.overview.isNotEmpty) ...[
          ThemedContentCard(
            section: SiteSection.projects,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  project.overview,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.65,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (project.highlights.isNotEmpty) ...[
          ThemedContentCard(
            section: SiteSection.projects,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Key Outcomes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                for (final highlight in project.highlights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.redBorder,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            highlight,
                            style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.55,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (project.architectureNotes.isNotEmpty ||
            project.techStack.isNotEmpty) ...[
          ThemedContentCard(
            section: SiteSection.projects,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Architecture Notes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (project.architectureNotes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    project.architectureNotes,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.65,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (project.techStack.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tech in project.techStack)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.redDark,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.redBorder),
                          ),
                          child: StrokedText(
                            tech,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        if (project.markdownBody != null &&
            project.markdownBody!.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          ThemedContentCard(
            section: SiteSection.projects,
            child: MarkdownContent(
              markdown: project.markdownBody!,
              section: SiteSection.projects,
            ),
          ),
        ],
      ],
    );
  }
}

class _ProjectExternalButton extends StatelessWidget {
  const _ProjectExternalButton({
    required this.label,
    required this.icon,
    required this.url,
  });

  final String label;
  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderBright),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.textPrimary),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.open_in_new_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
