import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/links_modal.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class CareerPage extends StatelessWidget {
  const CareerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final career = SiteContentScope.of(context).career;

    return SectionPageFrame(
      section: SiteSection.career,
      title: career.title,
      subtitle: career.subtitle,
      children: [
        if (career.metrics.isNotEmpty) ...[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final metric in career.metrics)
                _MetricBox(value: metric.value, label: metric.label),
            ],
          ),
          const SizedBox(height: 26),
        ],
        if (career.roles.isEmpty)
          EmptySectionCard(
            section: SiteSection.career,
            title: 'Career timeline coming soon',
            message: career.emptyMessage,
            actions: [
              OutlinedButton.icon(
                onPressed: () => LinksModal.show(context),
                icon: const Icon(Icons.public_rounded, size: 17),
                label: const Text('View External Links'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/projects'),
                icon: const Icon(Icons.code_rounded, size: 17),
                label: const Text('Browse Projects'),
              ),
            ],
          )
        else
          for (final role in career.roles)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _CareerRoleCard(role: role),
            ),
        if (career.education.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Education',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          for (final edu in career.education)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ThemedContentCard(
                section: SiteSection.career,
                padding: const EdgeInsets.all(20),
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
                          edu.field,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brownDark,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: AppColors.brownBorder),
                          ),
                          child: StrokedText(
                            edu.period,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      edu.institution,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (edu.details.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        edu.details,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.55,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
        if (career.certifications.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Certifications',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ThemedContentCard(
            section: SiteSection.career,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < career.certifications.length; i++) ...[
                  _CertificationRow(cert: career.certifications[i]),
                  if (i < career.certifications.length - 1)
                    const Divider(height: 20, color: AppColors.borderSubtle),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CertificationRow extends StatelessWidget {
  const _CertificationRow({required this.cert});

  final CertificationItem cert;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(
            Icons.verified_outlined,
            size: 18,
            color: AppColors.brownBorder,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cert.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                cert.issuer.isNotEmpty
                    ? '${cert.issuer}  •  ${cert.date}'
                    : cert.date,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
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
      width: 190,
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
            role.location.isNotEmpty
                ? '${role.company}  •  ${role.location}'
                : role.company,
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
          if (role.achievements.isNotEmpty) ...[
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
          ],
          if (role.skills.isNotEmpty) ...[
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
        ],
      ),
    );
  }
}
