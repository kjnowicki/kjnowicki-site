import 'package:flutter/material.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final Map<String, GlobalKey> _sectionKeys = {};

  GlobalKey _keyFor(String id) {
    return _sectionKeys.putIfAbsent(id, GlobalKey.new);
  }

  Future<void> _scrollToSection(String id) async {
    final targetContext = _sectionKeys[id]?.currentContext;
    if (targetContext == null) return;
    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = SiteContentScope.of(context).profile;

    final tocEntries = <(String id, String label)>[
      for (var i = 0; i < profile.perspectives.length; i++)
        (
          profile.perspectives[i].id.isNotEmpty
              ? profile.perspectives[i].id
              : 'perspective-$i',
          profile.perspectives[i].title,
        ),
      if (profile.skillGroups.isNotEmpty) ('toolbox', 'Toolbox & Focus Areas'),
      if (profile.languages.isNotEmpty) ('languages', 'Languages'),
    ];

    return SectionPageFrame(
      section: SiteSection.about,
      title: profile.aboutTitle,
      subtitle: profile.aboutSubtitle,
      children: [
        // Concise intro + clickable Table of Contents
        ThemedContentCard(
          section: SiteSection.about,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (profile.aboutHeading.isNotEmpty) ...[
                Text(
                  profile.aboutHeading,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (profile.aboutIntro.isNotEmpty)
                Text(
                  profile.aboutIntro,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.65,
                    color: AppColors.textSecondary,
                  ),
                ),
              if (profile.aboutHighlights.isNotEmpty) ...[
                const SizedBox(height: 14),
                for (final point in profile.aboutHighlights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.blueBorder,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            point,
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
              if (tocEntries.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Divider(height: 1, color: AppColors.borderSubtle),
                const SizedBox(height: 14),
                const Text(
                  'On this page',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                for (final (id, label) in tocEntries)
                  _TocLinkRow(
                    key: Key('about_toc_$id'),
                    label: label,
                    onTap: () => _scrollToSection(id),
                  ),
              ],
            ],
          ),
        ),
        if (profile.perspectives.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'How I Work & What Drives Me',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < profile.perspectives.length; i++)
            Padding(
              key: _keyFor(
                profile.perspectives[i].id.isNotEmpty
                    ? profile.perspectives[i].id
                    : 'perspective-$i',
              ),
              padding: const EdgeInsets.only(bottom: 14),
              child: ThemedContentCard(
                section: SiteSection.about,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.perspectives[i].title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      profile.perspectives[i].body,
                      style: const TextStyle(
                        fontSize: 14.8,
                        height: 1.65,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (profile.skillGroups.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Toolbox & Focus Areas',
            key: _keyFor('toolbox'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          for (final group in profile.skillGroups)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ThemedContentCard(
                section: SiteSection.about,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final skill in group.items)
                          SectionColorChip(
                            label: skill,
                            section: SiteSection.about,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (profile.languages.isNotEmpty) ...[
          const SizedBox(height: 10),
          ThemedContentCard(
            key: _keyFor('languages'),
            section: SiteSection.about,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Languages',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final lang in profile.languages)
                      SectionColorChip(
                        label: lang,
                        section: SiteSection.about,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (profile.principleQuote.isNotEmpty) ...[
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.blueDark.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.blueBorder, width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (profile.principleTitle.isNotEmpty) ...[
                  StrokedText(
                    profile.principleTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                StrokedText(
                  profile.principleQuote,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TocLinkRow extends StatefulWidget {
  const _TocLinkRow({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  State<_TocLinkRow> createState() => _TocLinkRowState();
}

class _TocLinkRowState extends State<_TocLinkRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textColor =
        _hovered ? AppColors.textPrimary : AppColors.textSecondary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: _hovered ? Colors.white : AppColors.blueBorder,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                    decoration: TextDecoration.underline,
                    decorationColor:
                        _hovered ? Colors.white : AppColors.blueBorder,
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
