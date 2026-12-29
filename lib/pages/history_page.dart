import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/site_content_scope.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/section_page_frame.dart';
import '../widgets/stroked_text.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedCategory = 'All';

  SiteSection _badgeSectionForCategory(String category) {
    switch (category) {
      case 'Site Update':
        return SiteSection.about;
      case 'Personal':
        return SiteSection.articles;
      case 'Milestone':
        return SiteSection.projects;
      default:
        return SiteSection.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyData = SiteContentScope.of(context).historyData;
    final entries = historyData.entries;
    final categories = <String>[
      'All',
      ...{for (final e in entries) e.category},
    ];
    final activeCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'All';

    final filteredEntries = activeCategory == 'All'
        ? entries
        : entries.where((e) => e.category == activeCategory).toList();

    return SectionPageFrame(
      section: SiteSection.history,
      title: historyData.title,
      subtitle: historyData.subtitle,
      children: [
        if (entries.isEmpty)
          EmptySectionCard(
            section: SiteSection.history,
            title: 'No updates yet',
            message: historyData.emptyMessage,
          )
        else ...[
          if (categories.length > 2) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final category in categories)
                  _CategoryFilterChip(
                    label: category,
                    selected: activeCategory == category,
                    onTap: () => setState(() => _selectedCategory = category),
                  ),
              ],
            ),
            const SizedBox(height: 22),
          ],
          for (final entry in filteredEntries)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ThemedContentCard(
                section: SiteSection.history,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          entry.date,
                          style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                            color: AppColors.textMuted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _badgeSectionForCategory(entry.category)
                                .fillColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _badgeSectionForCategory(entry.category)
                                  .borderColor,
                            ),
                          ),
                          child: StrokedText(
                            entry.category,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      entry.title,
                      style: const TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.summary,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.55,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (entry.details.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        entry.details,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (entry.relatedPath != null) ...[
                      const SizedBox(height: 14),
                      TextButton.icon(
                        onPressed: () => context.go('/${entry.relatedPath}'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          backgroundColor:
                              AppColors.surfaceElevated.withValues(alpha: 0.9),
                          side: const BorderSide(color: AppColors.borderBright),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: Text(
                          'Open ${entry.relatedPath}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.historyDark
                : AppColors.surface.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? Colors.white : AppColors.borderSubtle,
              width: selected ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
