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
  static const Set<String> _defaultCategories = {'Milestone', 'Personal'};

  Set<String>? _selectedCategories;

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

  Set<String> _resolveSelected(List<String> availableCategories) {
    if (_selectedCategories != null) {
      return _selectedCategories!
          .where(availableCategories.contains)
          .toSet();
    }
    final defaultsPresent = _defaultCategories
        .where(availableCategories.contains)
        .toSet();
    return defaultsPresent.isNotEmpty
        ? defaultsPresent
        : availableCategories.toSet();
  }

  void _toggleCategory(String category, List<String> availableCategories) {
    final next = Set<String>.from(_resolveSelected(availableCategories));
    if (next.contains(category)) {
      next.remove(category);
    } else {
      next.add(category);
    }
    setState(() => _selectedCategories = next);
  }

  void _toggleAll(List<String> availableCategories) {
    final current = _resolveSelected(availableCategories);
    final allSelected = current.length == availableCategories.length;
    setState(() {
      _selectedCategories = allSelected
          ? <String>{}
          : availableCategories.toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyData = SiteContentScope.of(context).historyData;
    final entries = historyData.entries;
    final availableCategories = <String>[
      ...{for (final e in entries) e.category},
    ];
    final selected = _resolveSelected(availableCategories);
    final allSelected = availableCategories.isNotEmpty &&
        selected.length == availableCategories.length;

    final filteredEntries = entries
        .where((e) => selected.contains(e.category))
        .toList();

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
          if (availableCategories.length > 1) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _CategoryFilterChip(
                  key: const Key('history_filter_all'),
                  label: 'All',
                  selected: allSelected,
                  onTap: () => _toggleAll(availableCategories),
                ),
                for (final category in availableCategories)
                  _CategoryFilterChip(
                    key: Key('history_filter_$category'),
                    label: category,
                    selected: selected.contains(category),
                    showCheckmark: true,
                    onTap: () =>
                        _toggleCategory(category, availableCategories),
                  ),
              ],
            ),
            const SizedBox(height: 22),
          ],
          if (filteredEntries.isEmpty)
            EmptySectionCard(
              section: SiteSection.history,
              title: 'No categories selected',
              message:
                  'Select one or more update categories above to view entries.',
              actions: [
                OutlinedButton.icon(
                  onPressed: () => setState(
                    () => _selectedCategories = availableCategories.toSet(),
                  ),
                  icon: const Icon(Icons.select_all_rounded, size: 17),
                  label: const Text('Show All Updates'),
                ),
              ],
            )
          else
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
                            backgroundColor: AppColors.surfaceElevated
                                .withValues(alpha: 0.9),
                            side:
                                const BorderSide(color: AppColors.borderBright),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon:
                              const Icon(Icons.arrow_forward_rounded, size: 16),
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
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheckmark = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheckmark;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCheckmark) ...[
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 16,
                  color: selected ? AppColors.textPrimary : AppColors.textMuted,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
