import 'package:flutter/material.dart';
import '../data/mock_site_data.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPageFrame(
      section: SiteSection.about,
      title: 'About Krzysztof Nowicki',
      subtitle:
          'QA Tech Lead & problem solver focused on calm engineering leadership, reliable automation, and shipping quality software at pace.',
      children: [
        ThemedContentCard(
          section: SiteSection.about,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How I approach engineering & quality',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'I believe great QA is neither an afterthought nor a gatekeeping department—it is an engineering discipline that makes every squad faster and braver. Whether I am reviewing a distributed architecture RFC, hunting down a flaky test race condition, or guiding a team through an incident, my goal is clarity and practical impact.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.65,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              for (final point in MockSiteData.aboutHighlights)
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
        const SizedBox(height: 20),

        // Core capabilities grid
        const Text(
          'Toolbox & Focus Areas',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        for (final group in MockSiteData.skillGroups)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: ThemedContentCard(
              section: SiteSection.about,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.key,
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
                      for (final skill in group.value)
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
        const SizedBox(height: 10),

        // Working principles banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.blueDark.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.blueBorder, width: 1.4),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StrokedText(
                'Problem-Solving Principle',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              StrokedText(
                '"Stabilize the signal first, isolate root causes with evidence, then leave the system simpler and safer than you found it."',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
