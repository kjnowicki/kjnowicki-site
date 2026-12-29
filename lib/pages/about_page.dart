import 'package:flutter/material.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = SiteContentScope.of(context).profile;

    return SectionPageFrame(
      section: SiteSection.about,
      title: profile.aboutTitle,
      subtitle: profile.aboutSubtitle,
      children: [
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
                const SizedBox(height: 12),
              ],
              if (profile.aboutIntro.isNotEmpty) ...[
                Text(
                  profile.aboutIntro,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.65,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (profile.aboutHighlights.isNotEmpty)
                  const SizedBox(height: 18),
              ],
              for (final point in profile.aboutHighlights)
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
          for (final perspective in profile.perspectives)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ThemedContentCard(
                section: SiteSection.about,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      perspective.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      perspective.body,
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
          const Text(
            'Toolbox & Focus Areas',
            style: TextStyle(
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
