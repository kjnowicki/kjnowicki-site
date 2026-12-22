import 'package:flutter/material.dart';
import '../data/mock_site_data.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class CareerPage extends StatelessWidget {
  const CareerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPageFrame(
      section: SiteSection.career,
      title: 'Career & Experience',
      subtitle:
          '9+ years across hands-on testing, automation engineering, and technical QA leadership. (Mocked CV data — ready to customize.)',
      children: [
        // Quick metrics strip
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            _MetricBox(value: '9+ yrs', label: 'Quality Engineering'),
            _MetricBox(value: '8', label: 'Engineers Mentored'),
            _MetricBox(value: '-85%', label: 'Release Sign-off Time'),
            _MetricBox(value: '98.5%', label: 'CI Stability SLO'),
          ],
        ),
        const SizedBox(height: 26),

        // Timeline of roles
        for (var i = 0; i < MockSiteData.careerRoles.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _CareerRoleCard(role: MockSiteData.careerRoles[i]),
          ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.brownDark.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brownBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StrokedText(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          StrokedText(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CareerRoleCard extends StatelessWidget {
  const _CareerRoleCard({required this.role});

  final CareerRole role;

  @override
  Widget build(BuildContext context) {
    return ThemedContentCard(
      section: SiteSection.career,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 8,
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                role.role,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brownDark,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppColors.brownBorder),
                ),
                child: StrokedText(
                  role.period,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${role.company}  •  ${role.location}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            role.summary,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          for (final item in role.achievements)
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
                      color: AppColors.brownBorder,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in role.skills)
                SectionColorChip(
                  label: skill,
                  section: SiteSection.career,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
