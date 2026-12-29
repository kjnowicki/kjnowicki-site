import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/site_models.dart';

/// Single-source repository loading real portfolio content from bundled
/// `content/*.json`, `content/**/*.md`, and compiled `content/knowledge_base.json`.
class SiteContentRepository {
  const SiteContentRepository({
    required this.profile,
    required this.linksDirectory,
    required this.career,
    required this.projectsData,
    required this.articlesData,
    required this.historyData,
    required this.predefinedQueries,
    required this.knowledgeBase,
  });

  final ProfileData profile;
  final LinksDirectoryData linksDirectory;
  final CareerData career;
  final ProjectsData projectsData;
  final ArticlesData articlesData;
  final HistoryData historyData;
  final List<PredefinedQuery> predefinedQueries;
  final KnowledgeBaseSnapshot knowledgeBase;

  List<ExternalLinkItem> get externalLinks => linksDirectory.links;
  List<ProjectItem> get projects => projectsData.projects;
  List<ArticleItem> get articles => articlesData.articles;
  List<HistoryEntry> get historyEntries => historyData.entries;
  List<CareerRole> get careerRoles => career.roles;

  static Future<SiteContentRepository> loadFromAssets({
    AssetBundle? bundle,
  }) async {
    final activeBundle = bundle ?? rootBundle;

    final profileJson = await _loadJsonMap(activeBundle, 'content/profile.json');
    final linksJson = await _loadJsonMap(activeBundle, 'content/links.json');
    final careerJson = await _loadJsonMap(activeBundle, 'content/career.json');
    final projectsJson =
        await _loadJsonMap(activeBundle, 'content/projects.json');
    final articlesJson =
        await _loadJsonMap(activeBundle, 'content/articles.json');
    final historyJson = await _loadJsonMap(activeBundle, 'content/history.json');
    final suggestionsJson =
        await _loadJsonMap(activeBundle, 'content/suggestions.json');
    final kbJson =
        await _loadJsonMap(activeBundle, 'content/knowledge_base.json');

    final rawProjects =
        (projectsJson['projects'] as List<dynamic>?) ?? const [];
    final projects = <ProjectItem>[];
    for (final raw in rawProjects.whereType<Map<String, dynamic>>()) {
      final mdPath = raw['markdownFile']?.toString().trim();
      String? mdBody;
      if (mdPath != null && mdPath.isNotEmpty) {
        mdBody = await _tryLoadString(activeBundle, mdPath);
      }
      projects.add(ProjectItem.fromJson(raw, markdownBody: mdBody));
    }

    final rawArticles =
        (articlesJson['articles'] as List<dynamic>?) ?? const [];
    final articles = <ArticleItem>[];
    for (final raw in rawArticles.whereType<Map<String, dynamic>>()) {
      final mdPath = raw['markdownFile']?.toString().trim();
      String? mdBody;
      if (mdPath != null && mdPath.isNotEmpty) {
        mdBody = await _tryLoadString(activeBundle, mdPath);
      }
      articles.add(ArticleItem.fromJson(raw, markdownBody: mdBody));
    }

    final rawQueries =
        (suggestionsJson['queries'] as List<dynamic>?) ?? const [];

    return SiteContentRepository(
      profile: ProfileData.fromJson(profileJson),
      linksDirectory: LinksDirectoryData.fromJson(linksJson),
      career: CareerData.fromJson(careerJson),
      projectsData: ProjectsData(
        title: projectsJson['title']?.toString() ?? 'Projects',
        subtitle: projectsJson['subtitle']?.toString() ?? '',
        emptyMessage: projectsJson['emptyMessage']?.toString() ??
            'No public projects are listed yet.',
        projects: projects,
      ),
      articlesData: ArticlesData(
        title: articlesJson['title']?.toString() ?? 'Articles',
        subtitle: articlesJson['subtitle']?.toString() ?? '',
        emptyMessage: articlesJson['emptyMessage']?.toString() ??
            'No published articles yet.',
        articles: articles,
      ),
      historyData: HistoryData.fromJson(historyJson),
      predefinedQueries: rawQueries
          .whereType<Map<String, dynamic>>()
          .map(PredefinedQuery.fromJson)
          .where((q) => q.question.isNotEmpty)
          .toList(),
      knowledgeBase: KnowledgeBaseSnapshot.fromJson(kbJson),
    );
  }

  /// Returns true when a named section actually holds real content.
  bool hasContentForKey(String? sectionKey) {
    if (sectionKey == null || sectionKey.trim().isEmpty) return true;
    switch (sectionKey.trim().toLowerCase()) {
      case 'about':
        return profile.aboutIntro.isNotEmpty ||
            profile.aboutHighlights.isNotEmpty;
      case 'career':
        return career.roles.isNotEmpty;
      case 'projects':
        return projects.isNotEmpty;
      case 'articles':
        return articles.isNotEmpty;
      case 'history':
        return historyEntries.isNotEmpty;
      case 'links':
        return externalLinks.isNotEmpty;
      default:
        return true;
    }
  }

  /// Queries filtered to only those whose required section has real content.
  List<PredefinedQuery> get activePredefinedQueries => predefinedQueries
      .where((q) => hasContentForKey(q.requiresSection))
      .toList();

  ProjectItem? findProjectBySlug(String slug) {
    for (final p in projects) {
      if (p.slug == slug) return p;
    }
    return null;
  }

  ArticleItem? findArticleBySlug(String slug) {
    for (final a in articles) {
      if (a.slug == slug) return a;
    }
    return null;
  }

  SubpagePreview? findSubpagePreview(String rawPath) {
    final clean = rawPath.trim().replaceFirst(RegExp(r'^/+'), '').toLowerCase();

    for (final p in projects) {
      if (p.relativePath.toLowerCase() == clean) {
        return SubpagePreview(
          path: p.relativePath,
          title: p.title,
          description: p.shortDescription,
          section: SiteSection.projects,
        );
      }
    }

    for (final a in articles) {
      if (a.relativePath.toLowerCase() == clean) {
        return SubpagePreview(
          path: a.relativePath,
          title: a.title,
          description: a.summary,
          section: SiteSection.articles,
        );
      }
    }

    switch (clean) {
      case 'about':
        return SubpagePreview(
          path: 'about',
          title: profile.aboutTitle,
          description: profile.aboutSubtitle,
          section: SiteSection.about,
        );
      case 'career':
        return SubpagePreview(
          path: 'career',
          title: career.title,
          description: career.subtitle,
          section: SiteSection.career,
        );
      case 'projects':
        return SubpagePreview(
          path: 'projects',
          title: projectsData.title,
          description: projectsData.subtitle,
          section: SiteSection.projects,
        );
      case 'articles':
        return SubpagePreview(
          path: 'articles',
          title: articlesData.title,
          description: articlesData.subtitle,
          section: SiteSection.articles,
        );
      case 'history':
      case 'blog':
        return SubpagePreview(
          path: 'history',
          title: historyData.title,
          description: historyData.subtitle,
          section: SiteSection.history,
        );
      default:
        return null;
    }
  }

  /// Returns a fixed-length list of [count] suggestions (up to total active
  /// queries) so the UI never jumps vertically while typing: matching queries
  /// appear first, followed by general suggestions to fill the remaining slots.
  ({List<PredefinedQuery> items, int matchedCount}) suggestQueriesWithMeta(
    String input, {
    int count = 5,
  }) {
    final available = activePredefinedQueries;
    if (available.isEmpty || count <= 0) {
      return (items: const [], matchedCount: 0);
    }

    // General fallback order: featured first, then remaining active queries.
    final generalOrder = <PredefinedQuery>[
      ...available.where((q) => q.featured),
      ...available.where((q) => !q.featured),
    ];

    final query = input.trim().toLowerCase();
    final tokens = query
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 2)
        .toList();

    // Require at least 2 characters before matching so single letters like "a"
    // do not produce noisy matches (while short acronyms like "cv" still match).
    if (query.length < 2 || tokens.isEmpty) {
      return (
        items: generalOrder.take(count).toList(),
        matchedCount: 0,
      );
    }

    final scored = <(PredefinedQuery, int)>[];
    for (final item in available) {
      var score = 0;
      final qLower = item.question.toLowerCase();
      if (qLower.contains(query)) {
        score += 10;
      }
      for (final token in tokens) {
        if (qLower.contains(token)) score += 4;
        for (final kw in item.keywords) {
          final kwLower = kw.toLowerCase();
          if (kwLower == token) {
            score += 6;
          } else if (kwLower.contains(token) || token.contains(kwLower)) {
            score += 3;
          }
        }
        for (final tag in item.tags) {
          final tagLower = tag.toLowerCase();
          if (tagLower == token) score += 5;
        }
      }
      if (score > 0) {
        scored.add((item, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    final matched = scored.map((e) => e.$1).toList();

    final combined = <PredefinedQuery>[];
    final seenQuestions = <String>{};
    for (final item in [...matched, ...generalOrder]) {
      if (seenQuestions.add(item.question)) {
        combined.add(item);
        if (combined.length >= count) break;
      }
    }

    return (
      items: combined,
      matchedCount: matched.length,
    );
  }

  /// Convenience wrapper returning the fixed-length suggestion list.
  List<PredefinedQuery> suggestQueries(String input, {int count = 5}) {
    return suggestQueriesWithMeta(input, count: count).items;
  }

  static Future<Map<String, dynamic>> _loadJsonMap(
    AssetBundle bundle,
    String assetPath,
  ) async {
    final raw = await bundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Expected JSON object in $assetPath');
    }
    return decoded;
  }

  static Future<String?> _tryLoadString(
    AssetBundle bundle,
    String assetPath,
  ) async {
    try {
      final raw = await bundle.loadString(assetPath);
      final trimmed = raw.trim();
      return trimmed.isEmpty ? null : trimmed;
    } catch (_) {
      return null;
    }
  }
}
