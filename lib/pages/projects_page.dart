import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/links_modal.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final projectsData = SiteContentScope.of(context).projectsData;

    return SectionPageFrame(
      section: SiteSection.projects,
      title: projectsData.title,
      subtitle: projectsData.subtitle,
      children: [
        if (projectsData.projects.isEmpty)
          EmptySectionCard(
            section: SiteSection.projects,
            title: 'Projects in preparation',
            message: projectsData.emptyMessage,
            actions: [
              OutlinedButton.icon(
                onPressed: () => LinksModal.show(context),
                icon: const Icon(Icons.public_rounded, size: 17),
                label: const Text('View External Links'),
              ),
            ],
          )
        else
          for (final project in projectsData.projects)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _ProjectCard(
                project: project,
                onOpen: () => context.go(project.routePath),
              ),
            ),
      ],
    );
  }
}

class _ProjectCard extends StatefulWidget {
  const _ProjectCard({
    required this.project,
    required this.onOpen,
  });

  final ProjectItem project;
  final VoidCallback onOpen;

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;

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
                  ? AppColors.redBorder
                  : AppColors.redBorder.withValues(alpha: 0.45),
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
                  color: AppColors.redGlow.withValues(alpha: 0.25),
                  blurRadius: 20,
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '/${p.relativePath}  •  ${p.year}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontFamily: 'monospace',
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.redDark,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: AppColors.redBorder),
                    ),
                    child: StrokedText(
                      p.status,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                p.shortDescription,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.55,
                  color: AppColors.textSecondary,
                ),
              ),
              if (p.techStack.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tech in p.techStack)
                      SectionColorChip(
                        label: tech,
                        section: SiteSection.projects,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Open project details',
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
